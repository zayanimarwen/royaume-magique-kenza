/// Modèle de l'apprenante : tentatives, état par compétence, maîtrise.
///
/// Deux notions distinctes, volontairement :
/// * le **niveau d'entraînement** ([SkillState.practice]) est calculé sur toutes
///   les réponses, y compris sur des contenus non validés. Il pilote l'adaptation
///   (difficulté, introduction de nouvelles compétences, révisions) ;
/// * la **maîtrise** ([SkillState.mastered]) n'est accordée que sur des preuves
///   issues de contenus validés manuellement par le parent, au premier essai,
///   sans aide, dans au moins deux jeux, sur au moins deux séances, dont un
///   pseudo-mot pour les correspondances de lecture.
library;

import 'dart:math' as math;

/// Une réponse de l'enfant (ou une validation parentale de lecture orale).
class Attempt {
  final DateTime at;
  final int session;
  final String activityId;
  final String mechanic;
  final List<String> skills;
  final String? itemId;
  final bool correct;
  final bool firstTry;
  final int hints;
  final bool assisted;
  final bool evaluative; // item validé manuellement
  final bool pseudo; // item pseudo-mot
  final bool parentValidated; // lecture à voix haute validée par le parent
  final bool speechUncertain; // jamais compté comme erreur
  final String? response;
  final String? expected;
  final String? confusedWith; // compétence du distracteur choisi

  const Attempt({
    required this.at,
    required this.session,
    required this.activityId,
    required this.mechanic,
    required this.skills,
    this.itemId,
    required this.correct,
    this.firstTry = true,
    this.hints = 0,
    this.assisted = false,
    this.evaluative = false,
    this.pseudo = false,
    this.parentValidated = false,
    this.speechUncertain = false,
    this.response,
    this.expected,
    this.confusedWith,
  });

  bool get autonomousSuccess => correct && firstTry && hints == 0 && !assisted;

  Map<String, dynamic> toJson() => {
        't': at.millisecondsSinceEpoch,
        's': session,
        'a': activityId,
        'm': mechanic,
        'k': skills,
        if (itemId != null) 'i': itemId,
        'c': correct,
        if (!firstTry) 'f': false,
        if (hints > 0) 'h': hints,
        if (assisted) 'as': true,
        if (evaluative) 'e': true,
        if (pseudo) 'p': true,
        if (parentValidated) 'pv': true,
        if (speechUncertain) 'su': true,
        if (response != null) 'r': response,
        if (expected != null) 'x': expected,
        if (confusedWith != null) 'cw': confusedWith,
      };

  factory Attempt.fromJson(Map<String, dynamic> j) => Attempt(
        at: DateTime.fromMillisecondsSinceEpoch(j['t'] as int),
        session: j['s'] as int,
        activityId: j['a'] as String,
        mechanic: j['m'] as String,
        skills: List<String>.from(j['k'] as List),
        itemId: j['i'] as String?,
        correct: j['c'] as bool,
        firstTry: (j['f'] ?? true) as bool,
        hints: (j['h'] ?? 0) as int,
        assisted: (j['as'] ?? false) as bool,
        evaluative: (j['e'] ?? false) as bool,
        pseudo: (j['p'] ?? false) as bool,
        parentValidated: (j['pv'] ?? false) as bool,
        speechUncertain: (j['su'] ?? false) as bool,
        response: j['r'] as String?,
        expected: j['x'] as String?,
        confusedWith: j['cw'] as String?,
      );
}

enum SkillStatus {
  nonDecouvert('Pas encore découvert'),
  decouverte('Découverte'),
  enCours('En cours d’acquisition'),
  aRevoir('À retravailler'),
  acquis('Acquis');

  final String label;
  const SkillStatus(this.label);
}

/// Preuve de maîtrise : réussite autonome sur item validé.
class Evidence {
  final int session;
  final String mechanic;
  final bool pseudo;
  const Evidence(this.session, this.mechanic, this.pseudo);
  Map<String, dynamic> toJson() => {'s': session, 'm': mechanic, if (pseudo) 'p': true};
  factory Evidence.fromJson(Map<String, dynamic> j) =>
      Evidence(j['s'] as int, j['m'] as String, (j['p'] ?? false) as bool);
}

class MasteryRules {
  final int minEvidence;
  final int minMechanics;
  final int minSessions;
  final bool requirePseudoForReading;
  final double minRecentAccuracy;
  final double practiceThreshold;
  final int minPracticeAttempts;
  final List<int> reviewIntervals; // en séances jouées
  final int maxReviewsPerSession;

  const MasteryRules({
    this.minEvidence = 4,
    this.minMechanics = 2,
    this.minSessions = 2,
    this.requirePseudoForReading = true,
    this.minRecentAccuracy = 0.8,
    this.practiceThreshold = 0.75,
    this.minPracticeAttempts = 6,
    this.reviewIntervals = const [1, 2, 4, 7, 12, 20],
    this.maxReviewsPerSession = 4,
  });
}

class SkillState {
  final String skillId;
  int attempts = 0;
  int successes = 0;
  int autonomousSuccesses = 0;
  int assistedSuccesses = 0;
  double practice = 0; // moyenne exponentielle 0..1
  final List<bool> recent = []; // 10 dernières réponses (autonomes réussies = true)
  final List<Evidence> evidence = [];
  final Map<String, int> confusions = {};
  int? introducedSession;
  int? lastSession;
  int reviewStage = 0;
  int? nextReviewSession;
  bool parentMarkedKnown = false;
  bool wasMastered = false;

  SkillState(this.skillId);

  static const _alpha = 0.25;

  void record(Attempt a, MasteryRules rules) {
    if (a.speechUncertain) return; // jamais pénalisant
    attempts++;
    lastSession = a.session;
    introducedSession ??= a.session;
    final value = a.autonomousSuccess ? 1.0 : (a.correct ? 0.5 : 0.0);
    practice = attempts == 1 ? value * 0.6 : practice + _alpha * (value - practice);
    if (a.correct) {
      successes++;
      if (a.autonomousSuccess) {
        autonomousSuccesses++;
      } else {
        assistedSuccesses++;
      }
    }
    recent.add(a.autonomousSuccess);
    if (recent.length > 10) recent.removeAt(0);
    if (a.confusedWith != null && !a.correct) {
      confusions[a.confusedWith!] = (confusions[a.confusedWith!] ?? 0) + 1;
    }
    if ((a.evaluative || a.parentValidated) && a.autonomousSuccess) {
      evidence.add(Evidence(a.session, a.parentValidated ? 'lecture_orale' : a.mechanic, a.pseudo));
      if (evidence.length > 40) evidence.removeAt(0);
    }
    // Révisions espacées comptées en séances.
    if (reviewStage == 0) {
      if (attempts >= rules.minPracticeAttempts && practice >= rules.practiceThreshold) {
        reviewStage = 1;
        nextReviewSession = a.session + rules.reviewIntervals[0];
      }
    } else if (nextReviewSession != null && a.session >= nextReviewSession!) {
      if (a.autonomousSuccess) {
        reviewStage = math.min(reviewStage + 1, rules.reviewIntervals.length);
      } else if (!a.correct) {
        reviewStage = math.max(1, reviewStage - 1);
      }
      nextReviewSession = a.session + rules.reviewIntervals[reviewStage - 1];
    }
    if (mastered(rules, isReading: false)) wasMastered = true;
  }

  double get recentAccuracy {
    final r = recent.length > 6 ? recent.sublist(recent.length - 6) : recent;
    if (r.isEmpty) return 0;
    return r.where((x) => x).length / r.length;
  }

  /// Maîtrise prouvée sur contenus validés.
  bool mastered(MasteryRules rules, {required bool isReading}) {
    if (parentMarkedKnown) return true;
    if (evidence.length < rules.minEvidence) return false;
    final mechanics = evidence.map((e) => e.mechanic).toSet();
    final sessions = evidence.map((e) => e.session).toSet();
    if (mechanics.length < rules.minMechanics || sessions.length < rules.minSessions) return false;
    if (isReading && rules.requirePseudoForReading && !evidence.any((e) => e.pseudo)) return false;
    return recentAccuracy >= rules.minRecentAccuracy || recent.length < 3;
  }

  /// Prête pour avancer (entraînement suffisant, même sans contenu validé).
  bool practiced(MasteryRules rules) =>
      parentMarkedKnown || (attempts >= rules.minPracticeAttempts && practice >= rules.practiceThreshold);

  /// Difficulté : 3 réponses consécutives ratées ne font pas régresser brutalement
  /// un acquis ; il faut une précision récente < 50 % sur au moins 5 réponses.
  bool struggling() {
    if (recent.length < 5) return false;
    final last5 = recent.sublist(recent.length - 5);
    return last5.where((x) => x).length / 5 < 0.5;
  }

  SkillStatus status(MasteryRules rules, {required bool isReading}) {
    if (attempts == 0 && !parentMarkedKnown) {
      return introducedSession == null ? SkillStatus.nonDecouvert : SkillStatus.decouverte;
    }
    final m = mastered(rules, isReading: isReading);
    if ((m || wasMastered || practiced(rules)) && struggling()) return SkillStatus.aRevoir;
    if (m) return SkillStatus.acquis;
    if (attempts < 3) return SkillStatus.decouverte;
    return SkillStatus.enCours;
  }

  bool reviewDue(int session) => nextReviewSession != null && nextReviewSession! <= session;

  Map<String, dynamic> toJson() => {
        'id': skillId,
        'n': attempts,
        'ok': successes,
        'auto': autonomousSuccesses,
        'help': assistedSuccesses,
        'p': practice,
        'r': recent.map((e) => e ? 1 : 0).toList(),
        'ev': evidence.map((e) => e.toJson()).toList(),
        'cf': confusions,
        if (introducedSession != null) 'is': introducedSession,
        if (lastSession != null) 'ls': lastSession,
        'rs': reviewStage,
        if (nextReviewSession != null) 'nr': nextReviewSession,
        if (parentMarkedKnown) 'pk': true,
        if (wasMastered) 'wm': true,
      };

  factory SkillState.fromJson(Map<String, dynamic> j) {
    final s = SkillState(j['id'] as String)
      ..attempts = j['n'] as int
      ..successes = j['ok'] as int
      ..autonomousSuccesses = (j['auto'] ?? 0) as int
      ..assistedSuccesses = (j['help'] ?? 0) as int
      ..practice = (j['p'] as num).toDouble()
      ..introducedSession = j['is'] as int?
      ..lastSession = j['ls'] as int?
      ..reviewStage = (j['rs'] ?? 0) as int
      ..nextReviewSession = j['nr'] as int?
      ..parentMarkedKnown = (j['pk'] ?? false) as bool
      ..wasMastered = (j['wm'] ?? false) as bool;
    s.recent.addAll([for (final v in (j['r'] as List? ?? const [])) v == 1]);
    s.evidence.addAll([for (final e in (j['ev'] as List? ?? const [])) Evidence.fromJson(e as Map<String, dynamic>)]);
    (j['cf'] as Map? ?? const {}).forEach((k, v) => s.confusions[k as String] = v as int);
    return s;
  }
}

/// Décision du moteur, expliquée au parent.
class EngineDecision {
  final DateTime at;
  final int session;
  final String activityId;
  final String skillId;
  final String reason;
  const EngineDecision(this.at, this.session, this.activityId, this.skillId, this.reason);
  Map<String, dynamic> toJson() =>
      {'t': at.millisecondsSinceEpoch, 's': session, 'a': activityId, 'k': skillId, 'r': reason};
  factory EngineDecision.fromJson(Map<String, dynamic> j) => EngineDecision(
      DateTime.fromMillisecondsSinceEpoch(j['t'] as int), j['s'] as int, j['a'] as String, j['k'] as String,
      j['r'] as String);
}

/// Séance de jeu (pour le temps de jeu et le bilan).
class SessionRecord {
  final int index;
  final DateTime start;
  DateTime end;
  int activities = 0;
  int stars = 0;
  int correct = 0;
  int answers = 0;
  SessionRecord(this.index, this.start, this.end);

  Duration get duration => end.difference(start);

  Map<String, dynamic> toJson() => {
        'i': index,
        's': start.millisecondsSinceEpoch,
        'e': end.millisecondsSinceEpoch,
        'a': activities,
        'st': stars,
        'c': correct,
        'n': answers,
      };
  factory SessionRecord.fromJson(Map<String, dynamic> j) => SessionRecord(
        j['i'] as int,
        DateTime.fromMillisecondsSinceEpoch(j['s'] as int),
        DateTime.fromMillisecondsSinceEpoch(j['e'] as int),
      )
        ..activities = (j['a'] ?? 0) as int
        ..stars = (j['st'] ?? 0) as int
        ..correct = (j['c'] ?? 0) as int
        ..answers = (j['n'] ?? 0) as int;
}

class LearnerModel {
  final Map<String, SkillState> skills = {};
  final List<Attempt> history = [];
  final List<EngineDecision> decisions = [];
  final List<SessionRecord> sessions = [];
  final Map<String, int> pairConfusions = {}; // « gpc.an|gpc.on » -> n
  int introducedReadingCount = 0; // nombre de correspondances introduites dans l'ordre
  MasteryRules rules;

  static const maxHistory = 6000;
  static const maxDecisions = 300;

  LearnerModel({this.rules = const MasteryRules()});

  int get currentSession => sessions.isEmpty ? 0 : sessions.last.index;

  SkillState state(String id) => skills.putIfAbsent(id, () => SkillState(id));

  void record(Attempt a) {
    for (final k in a.skills) {
      state(k).record(a, rules);
    }
    if (!a.correct && a.confusedWith != null && a.skills.isNotEmpty) {
      final pair = ([a.skills.first, a.confusedWith!]..sort()).join('|');
      pairConfusions[pair] = (pairConfusions[pair] ?? 0) + 1;
    }
    history.add(a);
    if (history.length > maxHistory) history.removeRange(0, history.length - maxHistory);
    if (sessions.isNotEmpty) {
      final s = sessions.last;
      if (!a.speechUncertain && !a.parentValidated) {
        s.answers++;
        if (a.correct) s.correct++;
      }
      s.end = a.at;
    }
  }

  void addDecision(EngineDecision d) {
    decisions.add(d);
    if (decisions.length > maxDecisions) decisions.removeRange(0, decisions.length - maxDecisions);
  }

  SessionRecord startSession(DateTime now) {
    final s = SessionRecord(currentSession + 1, now, now);
    sessions.add(s);
    return s;
  }

  /// Réinitialisation ciblée d'une compétence (espace parents).
  void resetSkill(String id) {
    skills.remove(id);
    pairConfusions.removeWhere((k, _) => k.split('|').contains(id));
  }

  Map<String, dynamic> toJson() => {
        'v': 1,
        'skills': [for (final s in skills.values) s.toJson()],
        'history': [for (final a in history) a.toJson()],
        'decisions': [for (final d in decisions) d.toJson()],
        'sessions': [for (final s in sessions) s.toJson()],
        'pairs': pairConfusions,
        'intro': introducedReadingCount,
      };

  factory LearnerModel.fromJson(Map<String, dynamic> j, {MasteryRules rules = const MasteryRules()}) {
    final m = LearnerModel(rules: rules);
    for (final s in (j['skills'] as List? ?? const [])) {
      final st = SkillState.fromJson(s as Map<String, dynamic>);
      m.skills[st.skillId] = st;
    }
    m.history.addAll([for (final a in (j['history'] as List? ?? const [])) Attempt.fromJson(a as Map<String, dynamic>)]);
    m.decisions.addAll(
        [for (final d in (j['decisions'] as List? ?? const [])) EngineDecision.fromJson(d as Map<String, dynamic>)]);
    m.sessions.addAll(
        [for (final s in (j['sessions'] as List? ?? const [])) SessionRecord.fromJson(s as Map<String, dynamic>)]);
    (j['pairs'] as Map? ?? const {}).forEach((k, v) => m.pairConfusions[k as String] = v as int);
    m.introducedReadingCount = (j['intro'] ?? 0) as int;
    return m;
  }
}
