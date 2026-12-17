/// Hôte de jeu commun à toutes les activités : consignes lues, Luna animée,
/// répétition, indices, pause, commandes vocales, enregistrement des réponses,
/// corrections et récompenses.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_controller.dart';
import '../app/providers.dart';
import '../app/themes.dart';
import '../core/pedagogy/exercise.dart';
import '../core/pedagogy/generators/comprehension_generators.dart';
import '../core/speech/closed_set.dart';
import '../ui/art/luna.dart';
import '../ui/art/props.dart';
import '../ui/art/scenery.dart';
import '../ui/widgets/common.dart';
import 'activities.dart';
import 'bridge.dart';
import 'mechanics/mechanics.dart';

class GameScreen extends ConsumerStatefulWidget {
  final String activityId;
  const GameScreen({super.key, required this.activityId});
  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> implements GameBridge {
  late AppController app;
  ActivityRun? run;
  String? error;
  int attemptNo = 1;
  int hints = 0;
  bool busy = false;
  bool paused = false;
  bool finished = false;
  ActivityResult? result;
  LunaMood mood = LunaMood.idle;
  final ValueNotifier<int> _hint = ValueNotifier(0);
  final ValueNotifier<int?> _voiceSel = ValueNotifier(null);
  int _exerciseKey = 0;
  bool _listening = false;
  int _mistakes = 0;

  @override
  void initState() {
    super.initState();
    app = ref.read(appProvider);
    final def = activityById(widget.activityId);
    if (def == null) {
      error = 'Activité inconnue.';
      return;
    }
    if (app.dailyCapReached) {
      error = 'cap';
      WidgetsBinding.instance.addPostFrameCallback((_) => app.lunaSays('session_cap_reached'));
      return;
    }
    run = app.startActivity(def);
    if (run == null) {
      error = 'Cette activité n’est pas encore disponible : il faut d’abord découvrir quelques sons.';
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _intro());
  }

  @override
  void dispose() {
    app.audio.stopVoice();
    app.speech.stop();
    _hint.dispose();
    _voiceSel.dispose();
    super.dispose();
  }

  Exercise get current => run!.exercises[run!.index];

  // ------------------------------------------------------------ GameBridge

  @override
  Exercise get exercise => current;
  @override
  ActivityDef get activity => run!.def;
  @override
  KingdomTheme get theme => app.theme;
  @override
  bool get reduceMotion => app.parent.reduceMotion;
  @override
  bool get coloredSyllables => app.parent.coloredSyllables;
  @override
  ValueListenable<int> get hintLevel => _hint;
  @override
  ValueListenable<int?> get voiceSelection => _voiceSel;

  @override
  Future<void> speak(String segment) => app.audio.say([segment]);

  @override
  void sfx(String name) => app.audio.sfx(name);

  @override
  List<String>? syllablesOf(String? itemId) {
    if (itemId == null) return null;
    final item = app.bank.readingItem(itemId);
    return item?.decomposition.writtenSyllables;
  }

  bool get _isParentCheck {
    final ex = current;
    return ex is ChoiceExercise && ex.choices.length == 2 && ex.choices.first.face.text == 'Bien lu';
  }

  @override
  Future<Verdict> submit(bool correct, {String? confusedWith, String? response}) async {
    if (busy || finished) return Verdict.retry;
    final ex = current;
    if (_isParentCheck) {
      app.parentValidation(run!, ex, correct);
      setState(() => mood = LunaMood.happy);
      unawaited(app.lunaSays(correct ? 'correct' : 'encourage_effort', isEncouragement: true));
      _next(delay: 1400);
      return Verdict.correct;
    }
    if (correct) {
      app.recordAnswer(run: run!, ex: ex, correct: true, attemptNumber: attemptNo, hints: hints, response: response);
      sfx(attemptNo == 1 ? 'success' : 'star');
      setState(() => mood = LunaMood.celebrating);
      busy = true;
      await app.lunaSays(attemptNo == 1 ? 'correct' : 'correct_after_help', isEncouragement: true);
      _next(delay: 500);
      return Verdict.correct;
    }
    app.recordAnswer(
      run: run!,
      ex: ex,
      correct: false,
      attemptNumber: attemptNo,
      hints: hints,
      confusedWith: confusedWith,
      response: response,
    );
    attemptNo++;
    sfx('soft_retry');
    if (attemptNo <= 2) {
      setState(() => mood = LunaMood.encouraging);
      unawaited(app.lunaSays('incorrect_first', isEncouragement: true));
      return Verdict.retry;
    }
    // Deuxième erreur : on montre la bonne réponse, sans pénalité.
    busy = true;
    setState(() => mood = LunaMood.encouraging);
    final line = app.lunaLine('show_correction');
    final segs = <String>[?line];
    if (ex.mode != ReadingMode.autonomous && ex.correction != null) segs.add(ex.correction!);
    if (ex.mode == ReadingMode.autonomous) segs.add('Regarde bien les lettres, on le relira ensemble plus tard.');
    unawaited(app.audio.say(segs));
    _next(delay: 3200);
    return Verdict.reveal;
  }

  @override
  void mistake({String? confusedWith}) {
    _mistakes++;
    sfx('soft_retry');
    if (confusedWith != null) {
      app.recordAnswer(run: run!, ex: current, correct: false, attemptNumber: 1, confusedWith: confusedWith);
    }
    setState(() => mood = LunaMood.encouraging);
    if (_mistakes % 2 == 1) unawaited(app.lunaSays('incorrect_first', isEncouragement: true));
  }

  @override
  void finish({int errors = 0, bool assisted = false}) {
    if (finished) return;
    final ex = current;
    if (ex is StoryExercise) {
      // Les questions et la remise en ordre suivent l'histoire.
      final ctx = app.genContext('story${ex.storyId}');
      final follow = <Exercise>[...storyQuestions(ctx, ex.storyId, run!.pick.difficulty), chronology(ctx, ex.storyId)];
      run!.exercises.insertAll(run!.index + 1, follow);
      app.recordAnswer(run: run!, ex: ex, correct: true, attemptNumber: 1, assisted: assisted);
      _next(delay: 300);
      return;
    }
    final total = errors > _mistakes ? errors : _mistakes;
    app.recordAnswer(
      run: run!,
      ex: ex,
      correct: true,
      attemptNumber: total == 0 ? 1 : 2,
      hints: hints,
      assisted: assisted || hints > 0,
    );
    sfx('great_success');
    setState(() => mood = LunaMood.celebrating);
    busy = true;
    unawaited(app.lunaSays(total == 0 ? 'correct_streak' : 'correct_after_help', isEncouragement: true));
    _next(delay: 1600);
  }

  // ------------------------------------------------------------ déroulé

  Future<void> _intro() async {
    final r = run!;
    final newSkills = app.takeNewSkills();
    final segs = <String>[];
    if (newSkills.isNotEmpty) {
      final s = app.curriculum.skill(newSkills.first);
      final l = app.lunaLine('new_sound', vars: {'sound': s.shortLabel});
      if (l != null) segs.add(l);
      if (s.ipa.isNotEmpty) segs.addAll(['§phoneme:${s.id}', '§phonemeex:${s.id}']);
    }
    segs.add(r.def.intro);
    setState(() => mood = LunaMood.talking);
    await app.audio.say(segs);
    if (!mounted) return;
    await _present();
  }

  /// Vrai une fois l'introduction terminée (une histoire ne démarre qu'après).
  bool _introDone = false;

  Future<void> _present() async {
    _introDone = true;
    attemptNo = 1;
    hints = 0;
    _mistakes = 0;
    _hint.value = 0;
    _voiceSel.value = null;
    busy = false;
    setState(() {
      mood = LunaMood.talking;
      _exerciseKey++;
    });
    if (app.audioSettings.autoReadQuestions) {
      await app.audio.say(_promptSegments(), instruction: true);
    } else {
      app.audio.lastInstruction = _promptSegments();
    }
    if (mounted) setState(() => mood = LunaMood.idle);
  }

  List<String> _promptSegments() {
    final ex = current;
    return [
      ex.prompt,
      if (ex.mode != ReadingMode.autonomous && ex.stimulusSpeak != null) ...['§pause:250', ex.stimulusSpeak!],
    ];
  }

  void _next({int delay = 800}) {
    Future.delayed(Duration(milliseconds: delay), () {
      if (!mounted || paused) return;
      final r = run!;
      if (r.index + 1 >= r.exercises.length) {
        _finishActivity();
      } else {
        r.index++;
        _present();
      }
    });
  }

  Future<void> _finishActivity() async {
    final res = app.finishActivity(run!);
    setState(() {
      finished = true;
      result = res;
      mood = LunaMood.celebrating;
    });
    sfx('trophy');
    final segs = <String>[];
    final l = app.lunaLine('reward_star', vars: {'stars': res.stars});
    if (l != null) segs.add(l);
    if (res.castlePartsAfter > res.castlePartsBefore) {
      sfx('castle_restore');
      final c = app.lunaLine('castle_progress');
      if (c != null) segs.add(c);
    }
    for (final t in res.trophies) {
      final tl = app.lunaLine('reward_trophy');
      segs.add(tl ?? 'Nouveau trophée : ${t.label} !');
    }
    if (app.sessionTimeUp && !app.breakAnnounced) {
      app.breakAnnounced = true;
      final p = app.lunaLine(app.parent.strictCap ? 'session_cap_warning' : 'pause_suggest');
      if (p != null) segs.add(p);
    }
    await app.audio.say(segs);
  }

  // ------------------------------------------------------------ boutons

  Future<void> _repeat() async {
    sfx('tap');
    setState(() => mood = LunaMood.talking);
    await app.audio.say(_promptSegments());
    if (mounted) setState(() => mood = LunaMood.idle);
  }

  Future<void> _giveHint() async {
    if (busy) return;
    hints++;
    _hint.value = hints;
    sfx('magic_wand');
    final ex = current;
    final line = app.lunaLine('hint_given');
    final segs = <String>[?line];
    if (ex.mode == ReadingMode.autonomous) {
      segs.add('Lis une syllabe à la fois, en suivant les couleurs.');
    } else if (ex.hint != null) {
      segs.add(ex.hint!);
    }
    setState(() => mood = LunaMood.thinking);
    await app.audio.say(segs);
    if (mounted) setState(() => mood = LunaMood.idle);
  }

  void _pause() {
    app.audio.stopVoice();
    setState(() {
      paused = true;
      mood = LunaMood.sleeping;
    });
    app.lunaSays('pause_start');
  }

  void _resume() {
    setState(() {
      paused = false;
      mood = LunaMood.idle;
    });
    app.lunaSays('pause_end').then((_) {
      if (mounted && !finished && !busy) _repeat();
    });
  }

  Future<void> _listen() async {
    if (_listening || busy) return;
    final ok = await app.speech.ensureReady(allowCloud: app.audioSettings.allowCloudSpeech);
    if (!ok) {
      unawaited(app.audio.sayOne('Le micro n’est pas disponible. Tu peux toucher l’écran.'));
      return;
    }
    await app.audio.stopVoice(); // jamais d'écoute pendant que Luna parle
    setState(() {
      _listening = true;
      mood = LunaMood.listening;
    });
    final heard = await app.speech.listenOnce();
    if (!mounted) return;
    setState(() {
      _listening = false;
      mood = LunaMood.idle;
    });
    if (heard == null || heard.trim().isEmpty) {
      unawaited(app.lunaSays('speech_not_understood'));
      return;
    }
    final cmd = parseCommand(heard);
    final ex = current;
    if (ex is ChoiceExercise) {
      final labels = [for (final c in ex.choices) c.face.text ?? (c.face.count != null ? '${c.face.count}' : '')];
      final idx = matchChoice(heard, labels);
      if (idx != null && cmd == null) {
        _voiceSel.value = idx;
        return; // la mécanique applique la sélection
      }
    }
    switch (cmd) {
      case VoiceCommand.repete || VoiceCommand.encore:
        await _repeat();
      case VoiceCommand.indice || VoiceCommand.aide:
        await _giveHint();
      case VoiceCommand.jeNeSaisPas:
        await app.lunaSays('idk_response');
        await _giveHint();
      case VoiceCommand.pause:
        _pause();
      case VoiceCommand.suivant:
        if (!busy) _next(delay: 0);
      case VoiceCommand.recommencer:
        _exerciseKey++;
        await _present();
      case VoiceCommand.oui || VoiceCommand.non || null:
        // Incertain : nouvelle tentative sans pénalité.
        await app.lunaSays('speech_not_understood');
    }
  }

  Future<void> _reportDialog() async {
    final noteCtl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Signaler cet exercice (adulte)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(current.prompt),
            TextField(
              controller: noteCtl,
              decoration: const InputDecoration(labelText: 'Qu’est-ce qui ne va pas ?'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Signaler')),
        ],
      ),
    );
    if (ok == true) {
      app.reportExercise(
        activityId: run!.def.id,
        itemId: current.itemId,
        prompt: current.prompt,
        note: noteCtl.text.trim().isEmpty ? null : noteCtl.text.trim(),
      );
    }
  }

  // ------------------------------------------------------------ rendu

  @override
  Widget build(BuildContext context) {
    final t = app.theme;
    if (error != null) return _errorView(t);
    final r = run!;
    // Retour Android : met d'abord le jeu en pause ; en pause (ou à la fin),
    // revient à la carte. Ne ferme jamais l'application.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (finished || paused) {
          context.go('/');
        } else {
          _pause();
        }
      },
      child: Scaffold(
        body: SceneryBackground.themed(
          kind: t.scene,
          animate: !reduceMotion,
          child: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    _topBar(t, r),
                    Expanded(
                      child: finished
                          ? _results(t)
                          : KeyedSubtree(
                              key: ValueKey('ex$_exerciseKey'),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                                child: (current is StoryExercise && !_introDone)
                                    ? const SizedBox.expand()
                                    : buildMechanic(this),
                              ),
                            ),
                    ),
                  ],
                ),
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: IgnorePointer(
                    child: ValueListenableBuilder<bool>(
                      valueListenable: app.audio.speaking,
                      builder: (_, talking, _) => LunaWidget(
                        mood: talking ? LunaMood.talking : mood,
                        talking: talking,
                        look: app.profile.lunaLook,
                        size: MediaQuery.sizeOf(context).shortestSide < 500 ? 92 : 130,
                        reduceMotion: reduceMotion,
                      ),
                    ),
                  ),
                ),
                if (paused) _pauseOverlay(t),
                if (_isParentCheck && !finished) _parentBanner(t),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(KingdomTheme t, ActivityRun r) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
    child: Row(
      children: [
        RoundIconButton(
          semanticLabel: 'Pause',
          color: t.primary,
          size: 60,
          icon: const Icon(Icons.pause_rounded, color: Colors.white, size: 34),
          onTap: finished ? null : _pause,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(onLongPress: finished ? null : _reportDialog, child: _progressDots(t, r)),
        ),
        if (app.audioSettings.microphoneOn && !finished) ...[
          RoundIconButton(
            semanticLabel: 'Parler',
            color: _listening ? const Color(0xFFE85A71) : t.secondary,
            size: 60,
            icon: Icon(_listening ? Icons.hearing_rounded : Icons.mic_rounded, color: Colors.white, size: 32),
            onTap: _listen,
          ),
          const SizedBox(width: 8),
        ],
        RoundIconButton(
          semanticLabel: 'Indice',
          color: t.accent,
          size: 60,
          icon: const Prop(kind: PropKind.magnifier, size: 36),
          onTap: finished ? null : _giveHint,
        ),
        const SizedBox(width: 8),
        RoundIconButton(
          semanticLabel: 'Réécouter',
          color: t.secondary,
          size: 60,
          icon: const SpeakerIcon(),
          onTap: finished ? null : _repeat,
        ),
      ],
    ),
  );

  Widget _progressDots(KingdomTheme t, ActivityRun r) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 6,
    runSpacing: 4,
    children: [
      for (var i = 0; i < r.exercises.length; i++)
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < r.index || finished ? t.accent : (i == r.index ? Colors.white : Colors.white54),
            border: Border.all(color: t.primary, width: 2),
          ),
        ),
    ],
  );

  Widget _results(KingdomTheme t) {
    final res = result!;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < res.stars; i++)
                  Padding(
                    padding: const EdgeInsets.all(6),
                    child: Prop(kind: PropKind.star, size: reduceMotion ? 70 : 84),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '+${res.stars} étoile${res.stars > 1 ? 's' : ''}',
              style: TextStyle(fontFamily: 'Andika', fontSize: 34, fontWeight: FontWeight.w700, color: t.ink),
            ),
            if (res.castlePartsAfter > res.castlePartsBefore)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Prop(kind: PropKind.castleSmall, size: 48),
                    const SizedBox(width: 8),
                    Text(
                      'Le château se répare !',
                      style: TextStyle(fontFamily: 'Andika', fontSize: 24, color: t.ink),
                    ),
                  ],
                ),
              ),
            for (final tr in res.trophies)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Prop(kind: PropKind.crown, size: 44),
                    const SizedBox(width: 8),
                    Text(
                      tr.label,
                      style: TextStyle(fontFamily: 'Andika', fontSize: 22, color: t.ink),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                PillButton(
                  label: 'Encore',
                  color: t.secondary,
                  leading: const Icon(Icons.replay_rounded, color: Colors.white),
                  onTap: app.dailyCapReached
                      ? null
                      : () => context.pushReplacement(
                          '/play/${widget.activityId}?n=${DateTime.now().millisecondsSinceEpoch}',
                        ),
                ),
                PillButton(
                  label: 'Retour au royaume',
                  color: t.primary,
                  leading: const Icon(Icons.castle_rounded, color: Colors.white),
                  onTap: () => context.go('/'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pauseOverlay(KingdomTheme t) => Positioned.fill(
    child: Container(
      color: const Color(0xCC1E1433),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LunaWidget(mood: LunaMood.sleeping, look: app.profile.lunaLook, size: 160, reduceMotion: reduceMotion),
            const SizedBox(height: 16),
            const Text(
              'Pause',
              style: TextStyle(fontFamily: 'Andika', fontSize: 40, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                PillButton(
                  label: 'Reprendre',
                  color: t.secondary,
                  onTap: _resume,
                  leading: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                ),
                PillButton(
                  label: 'Retour au royaume',
                  color: t.primary,
                  onTap: () => context.go('/'),
                  leading: const Icon(Icons.castle_rounded, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _parentBanner(KingdomTheme t) => Positioned(
    top: 78,
    left: 20,
    right: 20,
    child: IgnorePointer(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(14)),
        child: Text(
          'Pour l’adulte : écoutez la lecture, puis touchez « Bien lu » ou « À retravailler ».',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: t.ink),
        ),
      ),
    ),
  );

  Widget _errorView(KingdomTheme t) => Scaffold(
    body: SceneryBackground.themed(
      kind: t.scene,
      animate: false,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            // Téléphone en paysage : Luna plus petite, et le tout défile au
            // besoin (jamais de bouton coupé).
            final luna = (c.maxHeight * 0.32).clamp(90.0, 170.0);
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LunaWidget(
                        mood: error == 'cap' ? LunaMood.sleeping : LunaMood.thinking,
                        look: app.profile.lunaLook,
                        size: luna,
                      ),
                      const SizedBox(height: 12),
                      // Fond clair derrière le texte : il reste lisible
                      // devant les décors (château, collines).
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          child: Text(
                            error == 'cap' ? 'Luna est fatiguée : c’est l’heure de se reposer. À demain !' : error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontFamily: 'Andika', fontSize: c.maxHeight < 450 ? 21 : 26, color: t.ink),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      PillButton(label: 'Retour au royaume', color: t.primary, onTap: () => context.go('/')),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
