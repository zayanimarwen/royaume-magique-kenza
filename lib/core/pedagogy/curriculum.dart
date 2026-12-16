/// Graphe de compétences et inventaire des unités graphémiques.
///
/// Dart pur : aucune dépendance à Flutter, testable en isolation.
library;

enum SkillKind { gpc, rule, struct, phono, write, comp, math }

enum Domain { lecture, phonologie, ecriture, comprehension, maths }

Domain domainFromString(String s) => switch (s) {
      'lecture' => Domain.lecture,
      'phonologie' => Domain.phonologie,
      'ecriture' => Domain.ecriture,
      'comprehension' => Domain.comprehension,
      'maths' => Domain.maths,
      _ => throw ArgumentError('Domaine inconnu: $s'),
    };

const domainLabels = {
  Domain.lecture: 'Lecture',
  Domain.phonologie: 'Sons et syllabes',
  Domain.ecriture: 'Écriture',
  Domain.comprehension: 'Compréhension',
  Domain.maths: 'Mathématiques',
};

enum UnitType { vowel, consonant, silent }

class GraphemeUnit {
  final String token;
  final String letters;
  final String skill;
  final UnitType type;
  const GraphemeUnit(this.token, this.letters, this.skill, this.type);

  factory GraphemeUnit.fromJson(Map<String, dynamic> j) => GraphemeUnit(
        j['token'] as String,
        j['letters'] as String,
        j['skill'] as String,
        UnitType.values.byName(j['type'] as String),
      );
}

class Skill {
  final String id;
  final SkillKind kind;
  final Domain domain;
  final String label;
  final String ipa;
  final String level; // GS, CP, CE1
  final int defaultOrder;
  final List<String> prerequisites;
  final List<String> confusables;
  final List<String> examples;

  const Skill({
    required this.id,
    required this.kind,
    required this.domain,
    required this.label,
    this.ipa = '',
    required this.level,
    required this.defaultOrder,
    this.prerequisites = const [],
    this.confusables = const [],
    this.examples = const [],
  });

  bool get isReading => kind == SkillKind.gpc || kind == SkillKind.rule;

  /// Libellé court pour l'enfant ou les rapports : « ou », « ch »…
  String get shortLabel => label.split(' ').first;

  factory Skill.fromJson(Map<String, dynamic> j) => Skill(
        id: j['id'] as String,
        kind: SkillKind.values.byName(j['kind'] as String),
        domain: domainFromString(j['domain'] as String),
        label: j['label'] as String,
        ipa: (j['ipa'] ?? '') as String,
        level: j['level'] as String,
        defaultOrder: j['order'] as int,
        prerequisites: List<String>.from(j['prerequisites'] ?? const []),
        confusables: List<String>.from(j['confusables'] ?? const []),
        examples: List<String>.from(j['examples'] ?? const []),
      );
}

class Curriculum {
  final Map<String, GraphemeUnit> units;
  final Map<String, Skill> skills;

  Curriculum(this.units, this.skills);

  factory Curriculum.fromJson(Map<String, dynamic> j) {
    final units = <String, GraphemeUnit>{};
    for (final u in (j['units'] as List)) {
      final unit = GraphemeUnit.fromJson(u as Map<String, dynamic>);
      units[unit.token] = unit;
    }
    final skills = <String, Skill>{};
    for (final s in (j['skills'] as List)) {
      final skill = Skill.fromJson(s as Map<String, dynamic>);
      skills[skill.id] = skill;
    }
    return Curriculum(units, skills);
  }

  Skill skill(String id) {
    final s = skills[id];
    if (s == null) throw ArgumentError('Compétence inconnue: $id');
    return s;
  }

  Iterable<Skill> byKind(SkillKind k) => skills.values.where((s) => s.kind == k);
  Iterable<Skill> byDomain(Domain d) => skills.values.where((s) => s.domain == d);

  /// Correspondances lecture (gpc + règles) dans l'ordre par défaut.
  List<String> get defaultReadingOrder {
    final l = skills.values.where((s) => s.isReading).toList()
      ..sort((a, b) => a.defaultOrder.compareTo(b.defaultOrder));
    return [for (final s in l) s.id];
  }

  /// Ordre complet d'une liste personnalisée : les compétences lecture absentes
  /// de [custom] sont ajoutées à la fin dans l'ordre par défaut.
  List<String> normalizeReadingOrder(List<String>? custom) {
    final def = defaultReadingOrder;
    if (custom == null || custom.isEmpty) return def;
    final seen = <String>{};
    final out = <String>[];
    for (final id in custom) {
      if (skills[id]?.isReading == true && seen.add(id)) out.add(id);
    }
    for (final id in def) {
      if (seen.add(id)) out.add(id);
    }
    return out;
  }
}
