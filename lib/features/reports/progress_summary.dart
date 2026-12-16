/// Synthèse des progrès à partir des données réellement enregistrées.
///
/// Dart pur (aucune dépendance Flutter) : utilisée par le tableau de bord de
/// l'espace parents, le bilan PDF et les tests. Aucune valeur n'est inventée :
/// sans données, les compteurs restent à zéro et l'interface l'indique.
library;

import '../../core/pedagogy/curriculum.dart';
import '../../core/pedagogy/learner_model.dart';

/// Compteurs par statut pour un ensemble de compétences.
class StatusCounts {
  final Map<SkillStatus, int> counts;
  const StatusCounts(this.counts);

  int operator [](SkillStatus s) => counts[s] ?? 0;
  int get total => counts.values.fold(0, (a, b) => a + b);

  /// Compétences déjà rencontrées (au moins découvertes).
  int get started => total - this[SkillStatus.nonDecouvert];
}

/// Confusion fréquente entre deux compétences.
class ConfusionPair {
  final String a, b;
  final String labelA, labelB;
  final int count;
  const ConfusionPair(this.a, this.b, this.labelA, this.labelB, this.count);
}

class ProgressSummary {
  final Curriculum curriculum;
  final LearnerModel model;
  final DateTime now;

  ProgressSummary(this.curriculum, this.model, {DateTime? now}) : now = now ?? DateTime.now();

  bool get hasData => model.history.isNotEmpty || model.sessions.isNotEmpty;

  /// Statut d'une compétence (non rencontrée = « Pas encore découvert »).
  SkillStatus statusOf(Skill skill) {
    final st = model.skills[skill.id];
    if (st == null) return SkillStatus.nonDecouvert;
    return st.status(model.rules, isReading: skill.isReading);
  }

  StatusCounts countsFor(Iterable<Skill> skills) {
    final m = <SkillStatus, int>{for (final s in SkillStatus.values) s: 0};
    for (final sk in skills) {
      final s = statusOf(sk);
      m[s] = m[s]! + 1;
    }
    return StatusCounts(m);
  }

  StatusCounts get global => countsFor(curriculum.skills.values);

  Map<Domain, StatusCounts> get byDomain => {
        for (final d in Domain.values) d: countsFor(curriculum.byDomain(d)),
      };

  /// Pratique moyenne (0..1) des compétences rencontrées d'un domaine, ou null.
  double? averagePractice(Domain d) {
    final l = [
      for (final sk in curriculum.byDomain(d))
        if ((model.skills[sk.id]?.attempts ?? 0) > 0) model.skills[sk.id]!.practice,
    ];
    if (l.isEmpty) return null;
    return l.reduce((a, b) => a + b) / l.length;
  }

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Duration playedOn(DateTime day) => model.sessions
      .where((s) => _sameDay(s.start, day))
      .fold(Duration.zero, (t, s) => t + (s.duration.isNegative ? Duration.zero : s.duration));

  Duration get playedToday => playedOn(now);

  /// Temps de jeu des 7 derniers jours (aujourd'hui compris).
  Duration get playedLast7Days {
    final from = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    return model.sessions
        .where((s) => !s.start.isBefore(from))
        .fold(Duration.zero, (t, s) => t + (s.duration.isNegative ? Duration.zero : s.duration));
  }

  /// Temps de jeu par jour sur les 7 derniers jours (du plus ancien au plus récent).
  List<(DateTime, Duration)> get last7Days => [
        for (var i = 6; i >= 0; i--)
          () {
            final d = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
            return (d, playedOn(d));
          }(),
      ];

  /// Réponses comptées (hors incertitudes de reconnaissance vocale).
  Iterable<Attempt> get _answers => model.history.where((a) => !a.speechUncertain);

  int get totalAnswers => _answers.length;
  int get autonomousSuccesses => _answers.where((a) => a.autonomousSuccess).length;
  int get helpedSuccesses => _answers.where((a) => a.correct && !a.autonomousSuccess).length;
  int get notYet => _answers.where((a) => !a.correct).length;

  String labelOf(String skillId) => curriculum.skills[skillId]?.label ?? skillId;

  List<ConfusionPair> confusions({int limit = 10}) {
    final l = model.pairConfusions.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return [
      for (final e in l.take(limit))
        () {
          final p = e.key.split('|');
          final a = p.first, b = p.length > 1 ? p[1] : '';
          return ConfusionPair(a, b, labelOf(a), labelOf(b), e.value);
        }(),
    ];
  }

  /// Compétences d'un statut donné (ordre du référentiel).
  List<Skill> skillsWithStatus(SkillStatus status) {
    final l = curriculum.skills.values.where((s) => statusOf(s) == status).toList()
      ..sort((a, b) => a.defaultOrder.compareTo(b.defaultOrder));
    return l;
  }
}

/// « 1 h 05 min », « 12 min », « 40 s ».
String formatDuration(Duration d) {
  if (d.inSeconds <= 0) return '0 min';
  if (d.inMinutes == 0) return '${d.inSeconds} s';
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return '$m min';
  return '$h h ${m.toString().padLeft(2, '0')} min';
}

String _two(int n) => n.toString().padLeft(2, '0');

/// « 16/12/2026 »
String formatDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

/// « 16/12/2026 14:05 »
String formatDateTime(DateTime d) => '${formatDate(d)} ${_two(d.hour)}:${_two(d.minute)}';
