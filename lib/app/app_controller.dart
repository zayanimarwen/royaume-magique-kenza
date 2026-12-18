/// Contrôleur central : charge les contenus, les données locales, relie le
/// moteur pédagogique, l'audio, les récompenses et la sauvegarde automatique.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/audio/audio_manager.dart';
import '../core/dialogue/dialogue_engine.dart';
import '../core/pedagogy/adaptive_engine.dart';
import '../core/pedagogy/content.dart';
import '../core/pedagogy/content_bank.dart';
import '../core/pedagogy/curriculum.dart';
import '../core/pedagogy/exercise.dart';
import '../core/pedagogy/generators/gen_context.dart';
import '../core/pedagogy/learner_model.dart';
import '../core/rewards/rewards.dart';
import '../core/settings/settings.dart';
import '../core/speech/speech_service.dart';
import '../core/storage/local_store.dart';
import '../core/story/story.dart';
import '../games/activities.dart';
import 'profile.dart';
import 'themes.dart';

/// Raw JSON des contenus (chargés depuis les assets ou les tests).
class ContentSources {
  final Map<String, dynamic> curriculum;
  final List<dynamic> words, pseudo, sentences, stories;
  final Map<String, dynamic> dialogues;
  const ContentSources({
    required this.curriculum,
    required this.words,
    required this.pseudo,
    required this.sentences,
    required this.stories,
    required this.dialogues,
  });

  static Future<ContentSources> fromAssets() async {
    Future<dynamic> j(String f) async => jsonDecode(await rootBundle.loadString('assets/content/$f'));
    final words = [...(await j('words.json')) as List, ...(await j('words_sentences.json')) as List];
    return ContentSources(
      curriculum: await j('curriculum.json') as Map<String, dynamic>,
      words: words,
      pseudo: await j('pseudowords.json') as List,
      sentences: await j('sentences.json') as List,
      stories: await j('stories.json') as List,
      dialogues: await j('dialogues.json') as Map<String, dynamic>,
    );
  }
}

/// Une activité en cours : compétence choisie et exercices.
class ActivityRun {
  final ActivityDef def;
  final SkillPick pick;
  final List<Exercise> exercises;
  int index = 0;
  int firstTry = 0;
  int persevered = 0;
  int answered = 0;
  final DateTime started = DateTime.now();
  ActivityRun(this.def, this.pick, this.exercises);
}

class ActivityResult {
  final int stars;
  final List<Trophy> trophies;
  final int castlePartsBefore, castlePartsAfter;
  final List<String> newSkills;

  /// Progrès de l'aventure (fragments, clé, réveil, objet magique) à mettre en scène.
  final List<StoryEvent> story;
  const ActivityResult(
    this.stars,
    this.trophies,
    this.castlePartsBefore,
    this.castlePartsAfter,
    this.newSkills, [
    this.story = const [],
  ]);
}

class AppController extends ChangeNotifier {
  final LocalStore store;
  final ContentSources sources;
  late Curriculum curriculum;
  late ContentBank bank;
  late LearnerModel model;
  late AdaptiveEngine engine;
  late DialogueEngine dialogue;
  late AudioManager audio;
  final SpeechService speech = SpeechService();
  AudioSettings audioSettings = const AudioSettings();
  ParentSettings parent = const ParentSettings();
  Profile profile = const Profile();
  RewardsState rewards = RewardsState();
  Map<String, ContentOverride> overrides = {};
  List<Map<String, dynamic>> reports = [];
  final Set<String> recentItems = {};
  Timer? _saveTimer;
  bool initialized = false;
  final bool enableAudio;

  AppController({required this.store, required this.sources, this.enableAudio = true});

  KingdomTheme get theme => themeById(profile.themeId);

  // ------------------------------------------------------------ chargement

  Future<void> init() async {
    final s = store.readDoc('settings');
    if (s != null) {
      audioSettings = AudioSettings.fromJson((s['audio'] ?? const <String, dynamic>{}) as Map<String, dynamic>);
      parent = ParentSettings.fromJson((s['parent'] ?? const <String, dynamic>{}) as Map<String, dynamic>);
    }
    final p = store.readDoc('profile');
    if (p != null) profile = Profile.fromJson(p);
    final r = store.readDoc('rewards');
    if (r != null) rewards = RewardsState.fromJson(r);
    final o = store.readDoc('overrides');
    if (o != null) {
      overrides = {for (final e in o.entries) e.key: ContentOverride.fromJson(e.value as Map<String, dynamic>)};
    }
    final rep = store.readDoc('reports');
    if (rep != null) reports = List<Map<String, dynamic>>.from(rep['items'] as List? ?? const []);

    curriculum = Curriculum.fromJson(sources.curriculum);
    _buildBank();
    final l = store.readDoc('learner');
    model = l == null ? LearnerModel() : LearnerModel.fromJson(l);
    engine = AdaptiveEngine(curriculum: curriculum, bank: bank, model: model, config: _engineConfig());
    engine.updateIntroductions();
    dialogue = DialogueEngine(bank.dialogues, childName: profile.childName, companionName: profile.companionName);

    audio = AudioManager(audioSettings, silent: !enableAudio);
    audio.ipaOfSkill = (id) => curriculum.skills[id]?.ipa;
    audio.exampleOfSkill = (id) => curriculum.skills[id]?.examples.firstOrNull;
    audio.customAudioFor = _customAudioForText;
    audio.pronunciations = {profile.childName: profile.namePronunciation};
    if (enableAudio) await audio.init();
    initialized = true;
  }

  void _buildBank() {
    bank = ContentBank(
      curriculum: curriculum,
      wordsJson: sources.words,
      pseudoJson: sources.pseudo,
      sentencesJson: sources.sentences,
      storiesJson: sources.stories,
      dialoguesJson: sources.dialogues,
      overrides: overrides,
    );
  }

  EngineConfig _engineConfig() => EngineConfig(
    readingOrder: parent.readingOrder.isEmpty ? curriculum.defaultReadingOrder : parent.readingOrder,
    enabledDomains: {for (final d in parent.enabledDomains) domainFromString(d)},
    focusSkills: parent.focusSkills,
    disabledSkills: parent.disabledSkills,
    difficultyOffset: parent.difficultyOffset,
    maxLevel: parent.maxLevel,
  );

  String? _customAudioForText(String text) {
    // Audio remplacé par le parent : on retrouve l'item dont le texte correspond.
    for (final id in store.customAudioIds()) {
      final item = bank.readingItem(id);
      final t = item?.text ?? bank.sentence(id)?.text;
      if (t != null && t == text) return store.customAudio(id);
    }
    return null;
  }

  // ------------------------------------------------------------ sauvegarde

  void scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), save);
  }

  Future<void> save() async {
    _saveTimer?.cancel();
    await store.writeDoc('settings', {'audio': audioSettings.toJson(), 'parent': parent.toJson()});
    await store.writeDoc('profile', profile.toJson());
    await store.writeDoc('rewards', rewards.toJson());
    await store.writeDoc('learner', model.toJson());
    await store.writeDoc('overrides', {for (final e in overrides.entries) e.key: e.value.toJson()});
    await store.writeDoc('reports', {'items': reports});
  }

  // ------------------------------------------------------------ séances

  SessionRecord? _session;
  DateTime? _sessionStart;
  bool breakAnnounced = false;

  SessionRecord ensureSession() {
    final now = DateTime.now();
    if (_session == null || now.difference(_session!.end).inMinutes > 20) {
      _session = model.startSession(now);
      _sessionStart = now;
      breakAnnounced = false;
      final added = engine.updateIntroductions();
      if (added.isNotEmpty) _announcedNew.addAll(added);
      scheduleSave();
    }
    return _session!;
  }

  final List<String> _announcedNew = [];
  List<String> takeNewSkills() {
    final l = List<String>.from(_announcedNew);
    _announcedNew.clear();
    return l;
  }

  Duration get sessionElapsed => _sessionStart == null ? Duration.zero : DateTime.now().difference(_sessionStart!);

  /// Temps de jeu réel d'aujourd'hui (toutes séances).
  Duration get playedToday {
    final now = DateTime.now();
    var total = Duration.zero;
    for (final s in model.sessions) {
      if (s.start.year == now.year && s.start.month == now.month && s.start.day == now.day) {
        total += s.duration;
      }
    }
    return total;
  }

  /// Séance recommandée atteinte (pause proposée).
  bool get sessionTimeUp {
    final m = parent.sessionLength.minutes;
    if (m == 0) return sessionElapsed.inMinutes >= parent.breakReminderMinutes;
    return sessionElapsed.inMinutes >= m;
  }

  /// Plafond quotidien strict atteint : on ne lance plus de nouvelle activité.
  bool get dailyCapReached =>
      parent.strictCap && parent.dailyCapMinutes > 0 && playedToday.inMinutes >= parent.dailyCapMinutes;

  void endSession() {
    if (_session != null) _session!.end = DateTime.now();
    _session = null;
    _sessionStart = null;
    scheduleSave();
  }

  // ------------------------------------------------------------ activités

  List<ActivityDef> get availableActivities => [
    for (final a in activities)
      if (!parent.disabledActivities.contains(a.id) &&
          parent.enabledDomains.contains(a.domain.name) &&
          candidatesFor(a).isNotEmpty)
        a,
  ];

  // ---------------------------------------------------------- histoire

  /// Scènes d'histoire lancées automatiquement (ouverture, arrivée dans un
  /// monde, morceau du sort, clé, retour, repos). Les tests de l'écran
  /// d'accueil la coupent pour garder la carte au premier plan.
  bool autoStoryScenes = true;

  void markSceneSeen(String id) {
    if (id == 'visite' || rewards.story.scenes.contains(id)) return;
    rewards.story.scenes.add(id);
    scheduleSave();
  }

  /// Scène d'arrivée d'un monde de l'aventure (S01 à S08, dans l'ordre de
  /// [storyWorlds], comme `mondes` de assets/story/scenes.json).
  static String? arrivalSceneOf(String world) {
    final i = storyWorlds.indexWhere((w) => w.id == world);
    return i < 0 ? null : 'S${(i + 1).toString().padLeft(2, '0')}';
  }

  /// Scène à jouer en ouvrant la carte au lancement : l'ouverture de
  /// l'histoire une seule fois, puis « on se repose » si la pause est
  /// imposée, ou « le retour de Luna » au premier lancement d'une journée.
  String? launchScene(DateTime now, {required bool resting}) {
    if (!autoStoryScenes) return null;
    if (!rewards.story.scenes.contains('S00')) return 'S00';
    if (resting) return 'S18';
    // Après le réveil, au lancement suivant : Zakaria rejoint l'aventure.
    if (rewards.story.scenes.contains('S16') && !rewards.story.scenes.contains('S17')) return 'S17';
    final last = model.sessions.isEmpty ? null : model.sessions.last.end;
    if (last != null && (last.year, last.month, last.day) != (now.year, now.month, now.day)) return 'S09';
    return null;
  }

  /// Scène à jouer en arrivant dans un monde pour la première fois.
  String? arrivalScene(String world) {
    if (!autoStoryScenes) return null;
    final id = arrivalSceneOf(world);
    return id == null || rewards.story.scenes.contains(id) ? null : id;
  }

  /// Route de la scène qui raconte les événements d'une partie : l'étape de
  /// la tour d'abord, sinon la clé, sinon un morceau du sort.
  String? storySceneRoute(List<StoryEvent> events, String? Function(TowerStage) sceneForStage) {
    for (final e in events.reversed) {
      if (e case TowerStageChanged(:final stage)) {
        final id = sceneForStage(stage);
        if (id != null) return '/scene/$id';
      }
    }
    if (!autoStoryScenes) return null;
    for (final e in events.reversed) {
      if (e case KeyObtained(:final world?, gifted: false)) return '/scene/S11?monde=$world';
    }
    for (final e in events.reversed) {
      if (e case MagicObjectFound(:final world?)) return '/scene/S15?monde=$world';
    }
    for (final e in events.reversed) {
      if (e case FragmentFound(:final world?)) return '/scene/S10?monde=$world';
    }
    return null;
  }

  /// Activités autorisées par le parent mais pas encore ouvertes : la
  /// progression n'a pas atteint leurs compétences. Montrées avec un cadenas.
  List<ActivityDef> get lockedActivities {
    final open = {for (final a in availableActivities) a.id};
    return [
      for (final a in activities)
        if (!open.contains(a.id) &&
            !parent.disabledActivities.contains(a.id) &&
            parent.enabledDomains.contains(a.domain.name))
          a,
    ];
  }

  /// Ce que Luna dit quand Kenza touche un jeu encore fermé : jamais de
  /// reproche, seulement ce qui l'ouvrira.
  String lockedReason(ActivityDef a) => switch (a.domain) {
    Domain.maths => 'Ce jeu s’ouvrira quand tu auras encore un peu joué avec les nombres. Il arrive bientôt !',
    Domain.comprehension => 'Ce jeu s’ouvrira bientôt, quand tu liras quelques mots de plus. Continue l’aventure !',
    Domain.ecriture => 'Ce jeu s’ouvrira quand tu connaîtras un peu plus de lettres. Continue l’aventure !',
    _ => 'Ce jeu s’ouvrira quand tu auras découvert quelques sons de plus. Continue l’aventure !',
  };

  /// Compétences candidates d'une activité pour lesquelles un exercice peut
  /// réellement être généré avec les contenus actuels (sondage mis en cache).
  /// Évite de proposer, par exemple, « trouve le mot qui commence par [gn] »
  /// alors qu'aucun mot illustré ne commence ainsi.
  List<String> candidatesFor(ActivityDef a) {
    final cands = a.candidates(engine, parentReadAloud: parent.parentReadAloud);
    final stamp = '${engine.knownForDecoding().length}|${bank.hashCode}|${parent.parentReadAloud}';
    if (_genProbeStamp != stamp) {
      _genProbe.clear();
      _genProbeStamp = stamp;
    }
    return [
      for (final c in cands)
        if (_genProbe.putIfAbsent('${a.id}|$c', () => _probe(a, c))) c,
    ];
  }

  final Map<String, bool> _genProbe = {};
  String? _genProbeStamp;

  bool _probe(ActivityDef a, String skill) {
    for (var d = 1; d <= 3; d++) {
      for (var k = 0; k < 3; k++) {
        try {
          final ctx = GenContext(bank: bank, engine: engine, rng: math.Random(d * 97 + k), recentItems: {});
          a.generate(ctx, skill, d, parentReadAloud: parent.parentReadAloud);
          return true;
        } catch (_) {}
      }
    }
    return false;
  }

  /// Activité suggérée par Luna : varie les mécaniques, cible les besoins.
  ActivityDef? suggestActivity() {
    final avail = availableActivities;
    if (avail.isEmpty) return null;
    final lastActs = model.history.reversed.map((a) => a.activityId).toSet().take(3).toSet();
    final lastMech = {for (final id in lastActs) activityById(id)?.mechanic};
    ActivityDef? best;
    var bestScore = -1e9;
    final rng = math.Random(model.history.length + model.currentSession * 31);
    for (final a in avail) {
      var score = rng.nextDouble();
      if (lastActs.contains(a.id)) score -= 3;
      if (lastMech.contains(a.mechanic)) score -= 1;
      final cands = candidatesFor(a);
      for (final c in cands) {
        final b = engine.bucketOf(c);
        if (b == Bucket.revision && model.state(c).reviewDue(model.currentSession)) score += 0.8;
        if (model.state(c).struggling()) score += 0.6;
        if (parent.focusSkills.contains(c)) score += 1.2;
      }
      if (score > bestScore) {
        bestScore = score;
        best = a;
      }
    }
    return best;
  }

  /// Prépare une activité : compétence choisie par le moteur + exercices.
  ActivityRun? startActivity(ActivityDef def) {
    ensureSession();
    final cands = candidatesFor(def);
    if (cands.isEmpty) return null;
    final tried = <String>{};
    ActivityRun? fallback; // partie courte, faute de mieux
    for (var attempt = 0; attempt < 6; attempt++) {
      final pool = cands.where((c) => !tried.contains(c)).toList();
      if (pool.isEmpty) break;
      final pick = engine.pick(def.id, pool, log: attempt == 0);
      tried.add(pick.skillId);
      final ctx = GenContext(
        bank: bank,
        engine: engine,
        rng: engine.rngFor('${def.id}$attempt'),
        recentItems: recentItems,
      );
      final exs = <Exercise>[];
      final spare = <Exercise>[]; // répétitions mises de côté
      // Difficulté choisie par le moteur d'abord, puis les voisines si les
      // contenus ne suffisent pas à ce niveau.
      final diffs = [
        pick.difficulty,
        for (final d in [2, 1, 3])
          if (d != pick.difficulty) d,
      ];
      for (final d in diffs) {
        for (var i = 0; i < def.rounds * 2 && exs.length < def.rounds; i++) {
          try {
            final ex = def.generate(ctx, pick.skillId, d, parentReadAloud: parent.parentReadAloud);
            // Un même contenu au plus deux fois par partie (profil neuf :
            // évite cinq fois le même mot quand le choix est encore réduit).
            final id = ex.itemId;
            if (id != null && exs.where((e) => e.itemId == id).length >= 2) {
              spare.add(ex);
              continue;
            }
            exs.add(ex);
          } catch (e) {
            debugPrint('Génération ${def.id}/${pick.skillId}/d$d: $e');
          }
        }
        if (exs.length >= def.rounds) break;
      }
      // Contenus trop peu nombreux : la partie garde sa longueur, avec des
      // répétitions plutôt qu'une partie écourtée. Un seul contenu possible
      // (tout premier jour) : partie courte plutôt que cinq fois le même.
      final distinct = exs.map((e) => e.itemId).toSet().length;
      if (distinct < 2 && exs.length < def.rounds) {
        // Une autre compétence aura peut-être plus de contenus.
        if (exs.isNotEmpty) fallback ??= ActivityRun(def, pick, exs);
        continue;
      }
      for (final ex in spare) {
        if (exs.length >= def.rounds) break;
        exs.add(ex);
      }
      if (exs.isNotEmpty) {
        if (recentItems.length > 300) recentItems.clear();
        return ActivityRun(def, pick, exs);
      }
    }
    return fallback;
  }

  /// Exercices de suivi générés pendant une activité (questions d'histoire…).
  GenContext genContext(String salt) =>
      GenContext(bank: bank, engine: engine, rng: engine.rngFor(salt), recentItems: recentItems);

  /// Enregistre une réponse (jamais de pénalité ; incertitude vocale ignorée).
  void recordAnswer({
    required ActivityRun run,
    required Exercise ex,
    required bool correct,
    required int attemptNumber, // 1 = premier essai
    int hints = 0,
    bool assisted = false,
    String? confusedWith,
    String? response,
    bool parentValidated = false,
    bool speechUncertain = false,
  }) {
    final session = ensureSession();
    // Exercice tiré d'un contenu (mot, phrase, histoire) : compte pour la
    // maîtrise seulement si ce contenu est validé manuellement. Exercice
    // généré sans contenu (calcul, tracé, consigne) : compte, sauf s'il porte
    // sur une compétence de lecture (celle-ci exige des contenus validés).
    final skillIds = {...ex.skills, run.pick.skillId};
    final evaluative = ex.itemId != null
        ? bank.isEvaluative(ex.itemId!)
        : !skillIds.any((id) => curriculum.skills[id]?.isReading ?? false);
    model.record(
      Attempt(
        at: DateTime.now(),
        session: session.index,
        activityId: run.def.id,
        mechanic: run.def.mechanic.name,
        skills: skillIds.toList(),
        itemId: ex.itemId,
        correct: correct,
        firstTry: attemptNumber == 1,
        hints: hints,
        assisted: assisted,
        evaluative: evaluative,
        pseudo: ex.pseudo,
        parentValidated: parentValidated,
        speechUncertain: speechUncertain,
        response: response,
        expected: null,
        confusedWith: confusedWith,
      ),
    );
    if (correct) {
      if (attemptNumber == 1 && hints == 0 && !assisted) run.firstTry++;
      if (attemptNumber > 1) {
        run.persevered++;
        rewards.inc('persevered');
      }
      if (run.def.domain == Domain.maths) rewards.inc('math_ok');
      if (ex.mode == ReadingMode.autonomous) rewards.inc('read');
      if (run.def.mechanic == Mechanic.trace) rewards.inc('traced');
      if (ex is OrderExercise && run.def.domain == Domain.ecriture) rewards.inc('written');
    }
    run.answered++;
    scheduleSave();
  }

  int get castleParts {
    var points = 0;
    for (final s in model.skills.values) {
      final sk = curriculum.skills[s.skillId];
      if (sk == null) continue;
      if (s.practiced(model.rules)) points++;
      if (s.mastered(model.rules, isReading: sk.isReading)) points++;
    }
    // Un premier morceau dès la première activité terminée, puis 1 partie
    // pour 2 points de progrès réels (compétences entraînées ou maîtrisées).
    final first = rewards.count('activities') > 0 ? 1 : 0;
    return math.min(castlePartCountMax, first + points ~/ 2);
  }

  static const castlePartCountMax = 12;

  int get soundsPracticed =>
      model.skills.values.where((s) => curriculum.skills[s.skillId]?.isReading == true && s.attempts >= 3).length;

  ActivityResult finishActivity(ActivityRun run) {
    final before = castleParts;
    final items = run.exercises.length;
    final stars = starsForActivity(items: items, firstTry: run.firstTry, persevered: run.persevered);
    rewards.earn(stars);
    rewards.inc('activities');
    rewards.inc('act_${run.def.id}');
    final world = worldOfActivity(run.def.id);
    if (world != null) rewards.inc('world_${world.id}');
    _dailyQuest();
    if (run.def.mechanic == Mechanic.story) rewards.inc('stories');
    final s = ensureSession();
    s.activities++;
    s.stars += stars;
    s.end = DateTime.now();
    final added = engine.updateIntroductions();
    final after = castleParts;
    final won = rewards.checkTrophies(castleParts: after, soundsPracticed: soundsPracticed);
    _checkDiplomas();
    final story = updateStory(rewards.story, storyInputs);
    save();
    notifyListeners();
    return ActivityResult(stars, won, before, after, added, story);
  }

  /// Données lues par le moteur narratif.
  StoryInputs get storyInputs {
    bool practiced(String id) => model.skills[id]?.practiced(model.rules) ?? false;
    bool mastered(String id) =>
        model.skills[id]?.mastered(model.rules, isReading: curriculum.skills[id]?.isReading ?? false) ?? false;
    final enabled = parent.enabledDomains;
    final byId = {for (final a in activities) a.id: a};
    return StoryInputs(
      practiced: practiced,
      mastered: mastered,
      count: rewards.count,
      soundsPracticed: soundsPracticed,
      allowedStructures: engine.allowedStructures(engine.introducedReading()),
      readingSkills: engine.config.readingOrder,
      reviewedSkills: model.skills.values.where((s) => s.reviewStage >= 2).length,
      disabledWorlds: {
        for (final w in storyWorlds)
          if (w.activities.every((id) => byId[id] == null || !enabled.contains(byId[id]!.domain.name))) w.id,
      },
    );
  }

  /// Recalcule l'aventure hors activité (après un réglage parent, par exemple).
  List<StoryEvent> refreshStory() {
    final events = updateStory(rewards.story, storyInputs);
    if (events.isNotEmpty) {
      scheduleSave();
      notifyListeners();
    }
    return events;
  }

  /// Jeux terminés aujourd'hui pour la quête du jour (0 à 3).
  int get questProgress {
    final now = DateTime.now();
    final today = now.year * 10000 + now.month * 100 + now.day;
    return rewards.count('quest_day') == today ? math.min(3, rewards.count('quest_today')) : 0;
  }

  /// Quête du jour : 3 activités terminées dans la même journée.
  void _dailyQuest() {
    final now = DateTime.now();
    final today = now.year * 10000 + now.month * 100 + now.day;
    if (rewards.count('quest_day') != today) {
      rewards.counters['quest_day'] = today;
      rewards.counters['quest_today'] = 0;
    }
    rewards.inc('quest_today');
    if (rewards.count('quest_today') == 3) rewards.inc('quests');
  }

  void _checkDiplomas() {
    final have = {for (final d in rewards.diplomas) d.id};
    for (final sk in curriculum.skills.values.where((s) => s.isReading)) {
      final st = model.skills[sk.id];
      if (st == null) continue;
      if (st.mastered(model.rules, isReading: true) && !have.contains('dip_${sk.id}')) {
        rewards.diplomas.add(
          Diploma(
            'dip_${sk.id}',
            'Diplôme du son « ${sk.shortLabel} »',
            '${profile.childName} sait lire le son « ${sk.shortLabel} », vérifié sur des mots validés.',
          ),
        );
      }
    }
    if (castleParts >= 12 && !have.contains('dip_castle')) {
      rewards.diplomas.add(
        Diploma(
          'dip_castle',
          'Diplôme de la restauratrice du royaume',
          '${profile.childName} a restauré tout le château grâce à ses progrès.',
        ),
      );
    }
  }

  // ------------------------------------------------------------ profil & réglages

  void updateProfile(Profile p) {
    final themeChanged = p.themeId != profile.themeId;
    profile = p;
    dialogue
      ..childName = p.childName
      ..companionName = p.companionName;
    audio.pronunciations = {p.childName: p.namePronunciation};
    if (themeChanged) audio.playMusic(theme.music);
    scheduleSave();
    notifyListeners();
  }

  Future<void> updateAudio(AudioSettings s) async {
    audioSettings = s;
    await audio.applySettings(s);
    scheduleSave();
    notifyListeners();
  }

  void updateParent(ParentSettings p) {
    parent = p;
    engine.config = _engineConfig();
    engine.updateIntroductions();
    // Un monde désactivé offre sa clé : le réveil ne dépend jamais d'un réglage.
    updateStory(rewards.story, storyInputs);
    scheduleSave();
    notifyListeners();
  }

  bool buy(ShopItem item) {
    final ok = rewards.buy(item);
    if (ok) {
      scheduleSave();
      notifyListeners();
    }
    return ok;
  }

  void toggleDecoration(String key) {
    if (!rewards.placedDecorations.remove(key)) rewards.placedDecorations.add(key);
    rewards.checkTrophies(castleParts: castleParts, soundsPracticed: soundsPracticed);
    scheduleSave();
    notifyListeners();
  }

  void plantGarden(GardenItem item, ShopItem paidWith) {
    if (rewards.stars < paidWith.cost) return;
    rewards.stars -= paidWith.cost;
    rewards.garden.add(item);
    rewards.checkTrophies(castleParts: castleParts, soundsPracticed: soundsPracticed);
    scheduleSave();
    notifyListeners();
  }

  // ------------------------------------------------------------ contenus (parents)

  void setContentStatus(Iterable<String> ids, ContentStatus status, {String? comment}) {
    for (final id in ids) {
      final cur = overrides[id];
      overrides[id] = (cur ?? ContentOverride(updatedAt: DateTime.now())).copyWith(status: status, comment: comment);
    }
    _rebuildBank();
  }

  /// Correction d'un contenu (texte ou décomposition). Repasse en contrôle auto.
  String? correctContent(String id, {String? text, String? gpcs, String? comment}) {
    if (gpcs != null) {
      try {
        Decomposition.parse(gpcs, curriculum);
      } on FormatException catch (e) {
        return e.message;
      }
    }
    final cur = overrides[id] ?? ContentOverride(updatedAt: DateTime.now());
    overrides[id] = ContentOverride(
      status: ContentStatus.controleAuto,
      text: text ?? cur.text,
      gpcs: gpcs ?? cur.gpcs,
      comment: comment ?? cur.comment,
      hasCustomAudio: cur.hasCustomAudio,
      updatedAt: DateTime.now(),
    );
    _rebuildBank();
    return null;
  }

  Future<void> setCustomAudio(String id, Uint8List bytes) async {
    await store.setCustomAudio(id, base64Encode(bytes));
    final cur = overrides[id] ?? ContentOverride(updatedAt: DateTime.now());
    overrides[id] = cur.copyWith(hasCustomAudio: true);
    _rebuildBank();
  }

  Future<void> removeCustomAudio(String id) async {
    await store.removeCustomAudio(id);
    final cur = overrides[id];
    if (cur != null) {
      overrides[id] = ContentOverride(
        status: cur.status,
        text: cur.text,
        gpcs: cur.gpcs,
        comment: cur.comment,
        updatedAt: DateTime.now(),
      );
    }
    _rebuildBank();
  }

  void _rebuildBank() {
    _buildBank();
    engine = AdaptiveEngine(curriculum: curriculum, bank: bank, model: model, config: engine.config);
    scheduleSave();
    notifyListeners();
  }

  /// Signalement d'un exercice incorrect (depuis le jeu ou l'espace parents).
  void reportExercise({required String activityId, String? itemId, required String prompt, String? note}) {
    reports.add({
      'at': DateTime.now().toIso8601String(),
      'activity': activityId,
      'item': ?itemId,
      'prompt': prompt,
      'note': ?note,
    });
    if (itemId != null) setContentStatus([itemId], ContentStatus.aCorriger, comment: note ?? 'Signalé depuis le jeu');
    scheduleSave();
    notifyListeners();
  }

  /// Marque un signalement comme traité (le retire de la liste).
  void resolveReport(Map<String, dynamic> report) {
    reports.remove(report);
    scheduleSave();
    notifyListeners();
  }

  // ------------------------------------------------------------ compétences (parents)

  void markKnown(String skillId, bool known) {
    model.state(skillId).parentMarkedKnown = known;
    engine.updateIntroductions();
    scheduleSave();
    notifyListeners();
  }

  void resetSkill(String skillId) {
    model.resetSkill(skillId);
    scheduleSave();
    notifyListeners();
  }

  /// Validation parentale d'une lecture à voix haute.
  void parentValidation(ActivityRun run, Exercise ex, bool readCorrectly) {
    recordAnswer(run: run, ex: ex, correct: readCorrectly, attemptNumber: 1, parentValidated: true);
  }

  // ------------------------------------------------------------ sauvegarde/restauration

  String exportJson() => const JsonEncoder.withIndent(' ').convert(store.exportAll());

  Future<void> importJson(String raw) async {
    await save();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    await store.importAll(data);
    await _reload();
  }

  Future<void> wipeAll() async {
    await store.wipe();
    await _reload();
  }

  Future<void> _reload() async {
    audioSettings = const AudioSettings();
    parent = const ParentSettings();
    profile = const Profile();
    rewards = RewardsState();
    overrides = {};
    reports = [];
    final s = store.readDoc('settings');
    if (s != null) {
      audioSettings = AudioSettings.fromJson((s['audio'] ?? const <String, dynamic>{}) as Map<String, dynamic>);
      parent = ParentSettings.fromJson((s['parent'] ?? const <String, dynamic>{}) as Map<String, dynamic>);
    }
    final p = store.readDoc('profile');
    if (p != null) profile = Profile.fromJson(p);
    final r = store.readDoc('rewards');
    if (r != null) rewards = RewardsState.fromJson(r);
    final o = store.readDoc('overrides');
    if (o != null) {
      overrides = {for (final e in o.entries) e.key: ContentOverride.fromJson(e.value as Map<String, dynamic>)};
    }
    final rep = store.readDoc('reports');
    if (rep != null) reports = List<Map<String, dynamic>>.from(rep['items'] as List? ?? const []);
    final l = store.readDoc('learner');
    model = l == null ? LearnerModel() : LearnerModel.fromJson(l);
    _buildBank();
    engine = AdaptiveEngine(curriculum: curriculum, bank: bank, model: model, config: _engineConfig());
    engine.updateIntroductions();
    dialogue = DialogueEngine(bank.dialogues, childName: profile.childName, companionName: profile.companionName);
    audio.pronunciations = {profile.childName: profile.namePronunciation};
    await audio.applySettings(audioSettings);
    _session = null;
    notifyListeners();
  }

  // ------------------------------------------------------------ Luna

  /// Dit une réplique de contexte (si les encouragements sont actifs pour ce type).
  Future<void> lunaSays(String context, {Map<String, Object> vars = const {}, bool isEncouragement = false}) async {
    if (isEncouragement && !audioSettings.encouragementsOn) return;
    final l = dialogue.line(context, vars: vars);
    if (l != null) await audio.sayOne(l);
  }

  String? lunaLine(String context, {Map<String, Object> vars = const {}}) => dialogue.line(context, vars: vars);
}
