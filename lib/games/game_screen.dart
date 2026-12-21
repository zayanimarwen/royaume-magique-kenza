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
import '../core/story/story.dart';
import '../screens/child/map/map_data.dart';
import '../screens/child/scene/scene_player.dart';
import '../screens/child/trophies_screen.dart';
import '../ui/art/castle.dart';
import '../ui/art/luna.dart';
import '../ui/art/props.dart';
import '../ui/design/activity_icon.dart';
import '../ui/design/fairy.dart';
import '../ui/design/fx.dart';
import '../ui/design/world_backdrop.dart';
import '../ui/widgets/common.dart';
import 'activities.dart';
import 'bridge.dart';
import 'mechanics/mechanics.dart';
import '../ui/design/nav_icon.dart';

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

  /// Compteurs qui relancent les effets (réussite / encouragement).
  int _burst = 0;
  int _nudge = 0;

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
      error = app.lockedReason(def);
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
      setState(() {
        mood = LunaMood.celebrating;
        _burst++;
      });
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
      setState(() {
        mood = LunaMood.encouraging;
        _nudge++;
      });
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
    setState(() {
      mood = LunaMood.encouraging;
      _nudge++;
    });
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
    setState(() {
      mood = LunaMood.celebrating;
      _burst++;
    });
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
    for (final e in res.story) {
      final line = storyEventLine(e);
      if (line != null) segs.add(line);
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
        body: WorldBackdrop(
          activityId: widget.activityId,
          world: placeOfActivity(widget.activityId)?.id,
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
                        size: MediaQuery.sizeOf(context).height < 500
                            ? 70
                            : (MediaQuery.sizeOf(context).shortestSide < 500 ? 92 : 130),
                        reduceMotion: reduceMotion,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: MagicBurst(trigger: _burst, reduced: reduceMotion),
                ),
                Positioned.fill(
                  child: MagicBurst(
                    trigger: _nudge,
                    style: BurstStyle.gentle,
                    reduced: reduceMotion,
                    origin: const Alignment(-0.75, 0.7),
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

  /// Affiche directement la fenêtre de récompense (captures d'écran de test).
  @visibleForTesting
  void debugShowResult(ActivityResult r) => setState(() {
    finished = true;
    result = r;
    mood = LunaMood.celebrating;
  });

  // ------------------------------------------------------------ barre de jeu

  /// Barre du haut : pause, accueil, progression (gemmes), son, micro,
  /// indice et réécoute. Boutons plus petits sur téléphone.
  Widget _topBar(KingdomTheme t, ActivityRun r) => LayoutBuilder(
    builder: (context, c) {
      final narrow = c.maxWidth < 520 || MediaQuery.sizeOf(context).height < 500;
      final b = narrow ? 50.0 : 62.0;
      final gap = narrow ? 5.0 : 8.0;
      final icon = b * 0.52;
      final soundOn = app.audioSettings.musicOn || app.audioSettings.sfxOn;
      return Padding(
        padding: EdgeInsets.fromLTRB(narrow ? 6 : 12, 6, narrow ? 6 : 12, 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                FairyRoundButton(
                  key: const ValueKey('game_pause'),
                  semanticLabel: 'Pause',
                  color: t.primary,
                  size: b,
                  icon: NavIcon(Icons.pause_rounded, color: Colors.white, size: icon),
                  onTap: finished ? null : _pause,
                ),
                SizedBox(width: gap),
                FairyRoundButton(
                  key: const ValueKey('game_home'),
                  semanticLabel: 'Retour à la carte',
                  color: Fairy.lavande,
                  size: b,
                  icon: NavIcon(Icons.home_rounded, color: Colors.white, size: icon),
                  onTap: () => context.go('/'),
                ),
                // L'icône du jeu : l'enfant voit où elle est sans lire.
                if (!narrow || !app.audioSettings.microphoneOn) ...[
                  SizedBox(width: gap),
                  ExcludeSemantics(
                    child: ActivityIcon(
                      key: const ValueKey('game_activity_icon'),
                      id: r.def.id,
                      size: b * 1.05,
                      color: t.primary,
                    ),
                  ),
                ],
                const Spacer(),
                FairyRoundButton(
                  key: const ValueKey('game_sound'),
                  semanticLabel: soundOn ? 'Couper la musique' : 'Remettre la musique',
                  color: soundOn ? Fairy.turquoise : Colors.blueGrey.shade300,
                  size: b * 0.86,
                  // Musique coupée : note barrée (le haut-parleur reste réservé à « réécouter »).
                  icon: NavIcon(
                    soundOn ? Icons.music_note_rounded : Icons.music_off_rounded,
                    color: Colors.white,
                    size: icon * 0.9,
                  ),
                  onTap: () =>
                      app.updateAudio(app.audioSettings.copyWith(musicOn: !soundOn, sfxOn: !soundOn)).then((_) {
                        if (mounted) setState(() {});
                      }),
                ),
                if (app.audioSettings.microphoneOn && !finished) ...[
                  SizedBox(width: gap),
                  FairyRoundButton(
                    semanticLabel: 'Parler',
                    color: _listening ? Fairy.rose : t.secondary,
                    size: b,
                    icon: NavIcon(
                      _listening ? Icons.hearing_rounded : Icons.mic_rounded,
                      color: Colors.white,
                      size: icon,
                    ),
                    onTap: _listen,
                  ),
                ],
                SizedBox(width: gap),
                FairyRoundButton(
                  semanticLabel: 'Indice',
                  color: Fairy.or,
                  size: b,
                  icon: Prop(kind: PropKind.magnifier, size: icon * 1.1),
                  onTap: finished ? null : _giveHint,
                ),
                SizedBox(width: gap),
                FairyRoundButton(
                  key: const ValueKey('game_repeat'),
                  semanticLabel: 'Réécouter la consigne',
                  color: t.secondary,
                  size: b * 1.08,
                  icon: const SpeakerIcon(),
                  onTap: finished ? null : _repeat,
                ),
              ],
            ),
            if (!finished)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: GestureDetector(onLongPress: _reportDialog, child: _progressBar(t, r, narrow)),
              ),
          ],
        ),
      );
    },
  );

  /// Chemin de gemmes : une gemme par exercice, la gemme courante brille.
  Widget _progressBar(KingdomTheme t, ActivityRun r, bool narrow) {
    final n = r.exercises.length;
    final gem = narrow ? (n > 10 ? 14.0 : 18.0) : 22.0;
    return Semantics(
      label: 'Exercice ${r.index + 1} sur $n',
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: narrow ? 10 : 16, vertical: 5),
        decoration: BoxDecoration(
          color: Fairy.creme.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Fairy.or, width: 2.5),
          boxShadow: Fairy.softShadow(depth: 3, a: 0.16),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: narrow ? 4 : 7,
          runSpacing: 3,
          children: [
            for (var i = 0; i < n; i++)
              _Gem(
                size: i == r.index ? gem * 1.25 : gem,
                state: i < r.index ? 2 : (i == r.index ? 1 : 0),
                color: t.primary,
              ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ récompense

  Widget _results(KingdomTheme t) {
    final res = result!;
    final castle = res.castlePartsAfter > res.castlePartsBefore;
    final storyRoute = app.storySceneRoute(res.story, sceneForStage);
    // Téléphone couché : étoiles plus petites, gains côte à côte et boutons
    // à droite, pour tout voir sans défiler.
    final flat = MediaQuery.sizeOf(context).height < 500;
    final gains = [
      if (castle)
        _rewardRow(
          CastleRestoreBadge(
            before: res.castlePartsBefore,
            after: res.castlePartsAfter,
            reduceMotion: reduceMotion,
            fallback: const Prop(kind: PropKind.castleSmall, size: 46),
          ),
          'Le château se répare !',
          t,
          900,
        ),
      for (final tr in res.trophies) _rewardRow(TrophyMedal(id: tr.id, size: 48), tr.label, t, 1100),
      for (final e in res.story)
        if (_storyIcon(e) case final w?) _rewardRow(w, storyEventShort(e), t, 1300),
      // Quête du jour : une étoile de plus (jusqu'à la troisième).
      if (app.questProgress > 0 && app.rewards.count('quest_today') <= 3)
        _rewardRow(
          const Prop(kind: PropKind.star, size: 40),
          app.questProgress >= 3 ? 'Quête du jour réussie !' : 'Quête du jour : ${app.questProgress} / 3',
          t,
          1500,
        ),
    ];
    final buttons = [
      _bigChoice(
        key: const ValueKey('reward_again'),
        label: 'Encore',
        color: t.secondary,
        icon: Icons.replay_rounded,
        onTap: app.dailyCapReached
            ? null
            : () => context.pushReplacement('/play/${widget.activityId}?n=${DateTime.now().millisecondsSinceEpoch}'),
      ),
      _bigChoice(
        key: const ValueKey('reward_map'),
        label: 'La carte',
        color: t.primary,
        icon: Icons.castle_rounded,
        // L'histoire a avancé (tour, clé, morceau du sort) : on la raconte
        // avant de revenir à la carte.
        onTap: () => context.go(storyRoute ?? '/'),
      ),
    ];
    return Stack(
      children: [
        Positioned.fill(
          child: MagicBurst(
            trigger: 1,
            style: BurstStyle.reward,
            reduced: reduceMotion,
            origin: const Alignment(0, -0.35),
          ),
        ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: flat ? 780 : 560),
              child: Flex(
                direction: flat ? Axis.horizontal : Axis.vertical,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    flex: flat ? 1 : 0,
                    child: Column(
                      key: const ValueKey('reward_window'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const FairyRibbon(text: 'Bravo !', color: Fairy.rose, fontSize: 30),
                        const SizedBox(height: 6),
                        FairyPanel(
                          glow: 0.5,
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < res.stars; i++)
                                    PopIn(
                                      delay: Duration(milliseconds: 250 + 260 * i),
                                      reduced: reduceMotion,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4),
                                        child: Prop(kind: PropKind.star, size: flat ? 48 : (res.stars > 3 ? 58 : 76)),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('+${res.stars}', style: fairyNumber(flat ? 26 : 34, Fairy.orFonce)),
                              if (flat)
                                Wrap(alignment: WrapAlignment.center, spacing: 8, children: gains)
                              else
                                ...gains,
                            ],
                          ),
                        ),
                        if (!flat) ...[
                          const SizedBox(height: 14),
                          Wrap(spacing: 18, runSpacing: 12, alignment: WrapAlignment.center, children: buttons),
                        ],
                      ],
                    ),
                  ),
                  if (flat) ...[
                    const SizedBox(width: 20),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [buttons[0], const SizedBox(height: 10), buttons[1]],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _rewardRow(Widget icon, String text, KingdomTheme t, int delayMs) => PopIn(
    delay: Duration(milliseconds: delayMs),
    reduced: reduceMotion,
    child: Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 4, 14, 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Fairy.orClair, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 8),
            Flexible(
              child: Text(text, style: fairyTitle(20, t.ink, weight: 500), textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    ),
  );

  Widget? _storyIcon(StoryEvent e) => switch (e) {
    FragmentFound() => const Prop(kind: PropKind.feather, size: 40),
    KeyObtained() => const Prop(kind: PropKind.key, size: 42),
    TowerStageChanged() => const Prop(kind: PropKind.moon, size: 40),
    MagicObjectFound() => const Prop(kind: PropKind.wand, size: 40),
  };

  /// Gros bouton illustré : rond + mot court dessous (lisible sans lire).
  Widget _bigChoice({
    Key? key,
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback? onTap,
  }) => Column(
    key: key,
    mainAxisSize: MainAxisSize.min,
    children: [
      FairyRoundButton(
        semanticLabel: label,
        color: color,
        size: 84,
        icon: NavIcon(icon, color: Colors.white, size: 46),
        onTap: onTap,
      ),
      const SizedBox(height: 4),
      Text(label, style: fairyTitle(20, Fairy.nuit)),
    ],
  );

  Widget _pauseOverlay(KingdomTheme t) => Positioned.fill(
    child: Container(
      color: Fairy.nuit.withValues(alpha: 0.72),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LunaWidget(
                mood: LunaMood.sleeping,
                look: app.profile.lunaLook,
                size: MediaQuery.sizeOf(context).shortestSide < 500 ? 120 : 160,
                reduceMotion: reduceMotion,
              ),
              const SizedBox(height: 6),
              const FairyRibbon(text: 'Pause', color: Fairy.lavande, fontSize: 30),
              const SizedBox(height: 14),
              FairyPanel(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
                child: Wrap(
                  spacing: 22,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    _bigChoice(
                      key: const ValueKey('pause_resume'),
                      label: 'Reprendre',
                      color: t.secondary,
                      icon: Icons.play_arrow_rounded,
                      onTap: _resume,
                    ),
                    _bigChoice(
                      key: const ValueKey('pause_map'),
                      label: 'La carte',
                      color: t.primary,
                      icon: Icons.castle_rounded,
                      onTap: () => context.go('/'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _parentBanner(KingdomTheme t) => Positioned(
    top: 112,
    left: 20,
    right: 20,
    child: IgnorePointer(
      child: Center(
        child: FairyPanel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          borderWidth: 2.5,
          radius: 18,
          child: Text(
            'Pour l’adulte : écoutez la lecture, puis touchez « Bien lu » ou « À retravailler ».',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: t.ink),
          ),
        ),
      ),
    ),
  );

  Widget _errorView(KingdomTheme t) => Scaffold(
    body: WorldBackdrop(
      activityId: widget.activityId,
      world: placeOfActivity(widget.activityId)?.id,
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
                      FairyPanel(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Text(
                          error == 'cap' ? 'Luna est fatiguée : c’est l’heure de se reposer. À demain !' : error!,
                          textAlign: TextAlign.center,
                          style: fairyTitle(c.maxHeight < 450 ? 21 : 26, t.ink, weight: 500),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _bigChoice(
                        label: 'La carte',
                        color: t.primary,
                        icon: Icons.castle_rounded,
                        onTap: () => context.go('/'),
                      ),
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

/// Gemme de progression : 0 à venir, 1 en cours, 2 gagnée.
class _Gem extends StatelessWidget {
  const _Gem({required this.size, required this.state, required this.color});
  final double size;
  final int state;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Fairy.medium,
    width: size,
    height: size,
    decoration: ShapeDecoration(
      shape: StarBorder.polygon(
        sides: 6,
        pointRounding: 0.4,
        side: BorderSide(color: Fairy.dark(color, 0.15), width: 1.6),
      ),
      gradient: state == 2
          ? Fairy.goldGradient
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: state == 1
                  ? [Colors.white, Fairy.light(color, 0.35)]
                  : [Fairy.light(Fairy.lavande, 0.6), Fairy.light(Fairy.lavande, 0.35)],
            ),
      shadows: state == 1 ? [BoxShadow(color: Fairy.or.withValues(alpha: 0.7), blurRadius: 8)] : const [],
    ),
  );
}

/// Phrase dite par Luna pour un progrès de l'aventure (jamais de pression).
String? storyEventLine(StoryEvent e) {
  final w = e.world == null ? null : worldById(e.world!);
  return switch (e) {
    FragmentFound(:final index) =>
      index >= 3
          ? 'Le troisième fragment du sort ! Il brille de mille feux.'
          : 'Tu as trouvé un fragment du sort magique !',
    KeyObtained(:final gifted) =>
      gifted
          ? 'Voici une clé de cristal, offerte par ${w?.guardian ?? 'un ami du royaume'}.'
          : 'Une clé de cristal ! ${w?.guardian ?? 'Le gardien'} te la donne avec un grand sourire.',
    TowerStageChanged(:final stage) => towerStageLabel(stage),
    MagicObjectFound() => 'Tu as gagné ${w?.magicObject ?? 'un objet magique'} !',
  };
}

/// Libellé court affiché dans la fenêtre de récompense.
String storyEventShort(StoryEvent e) => switch (e) {
  FragmentFound(:final index) => 'Fragment du sort $index / 3',
  KeyObtained() => 'Clé de cristal',
  TowerStageChanged(stage: TowerStage.awake) => 'Zakaria est réveillé !',
  TowerStageChanged() => 'Zakaria se réveille un peu',
  MagicObjectFound(:final world) => worldById(world!)?.magicObject ?? 'Objet magique',
};
