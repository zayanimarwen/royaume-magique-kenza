/// Moteur narratif : l'aventure pour réveiller Zakaria.
///
/// Chaque monde est un chapitre. Ses 3 fragments du sort arrivent avec les
/// progrès réels mesurés par le moteur adaptatif (compétences entraînées,
/// compteurs), jamais avec un score ni un chrono. 3 fragments = 1 clé de
/// cristal ; les clés réveillent Zakaria par étapes (T0 à T4). La maîtrise
/// d'une compétence du monde donne un objet magique, en bonus.
///
/// Tout est calculé à partir des données existantes, puis mémorisé dès que
/// c'est gagné : rien ne se perd, même si une compétence repasse « à
/// retravailler ». Voir docs/graphics/STORYBOARD.md, § 3.
library;

import 'package:flutter/foundation.dart';

/// Données d'entrée, lues dans le modèle de l'enfant (pur, testable).
class StoryInputs {
  StoryInputs({
    required this.practiced,
    required this.mastered,
    required this.count,
    required this.soundsPracticed,
    required this.allowedStructures,
    required this.readingSkills,
    required this.reviewedSkills,
    this.disabledWorlds = const {},
  });

  /// Compétence entraînée (≥ 6 réponses, niveau ≥ 0,75) ou déclarée connue.
  final bool Function(String skill) practiced;

  /// Compétence maîtrisée (preuves validées, plusieurs jeux et séances).
  final bool Function(String skill) mastered;

  /// Compteurs de récompenses (`stories`, `written`, `world_<id>`, `act_<id>`…).
  final int Function(String counter) count;
  final int soundsPracticed;

  /// Structures syllabiques accessibles (`struct.vc`, `struct.cvc`…).
  final Set<String> allowedStructures;

  /// Correspondances graphème-phonème dans l'ordre d'introduction.
  final List<String> readingSkills;

  /// Compétences avec au moins une révision espacée réussie.
  final int reviewedSkills;

  /// Mondes dont toutes les activités sont désactivées par le parent : leur
  /// clé est offerte, le réveil ne dépend jamais d'un réglage.
  final Set<String> disabledWorlds;
}

/// Un fragment : sa condition et son explication pour le parent.
class FragmentRule {
  const FragmentRule(this.explanation, this.met);
  final String explanation;
  final bool Function(StoryInputs i) met;
}

/// Un monde (chapitre) du royaume.
class StoryWorld {
  const StoryWorld({
    required this.id,
    required this.name,
    required this.activities,
    required this.guardian,
    required this.magicObject,
    required this.magicRule,
    required this.fragments,
  });

  final String id;
  final String name;
  final List<String> activities;
  final String guardian;
  final String magicObject;
  final FragmentRule magicRule;

  /// Fragments 2 et 3 (le fragment 1 = première activité du monde terminée).
  final List<FragmentRule> fragments;

  List<FragmentRule> get allFragments => [
    FragmentRule('Terminer une première activité du monde.', (i) => i.count('world_$id') >= 1),
    ...fragments,
  ];
}

/// Voyelles de démarrage, hors du compte des correspondances nouvelles.
const starterVowels = {'gpc.a', 'gpc.i', 'gpc.o', 'gpc.u', 'gpc.e_acute', 'gpc.ou'};

int _newCorrespondences(StoryInputs i) =>
    i.readingSkills.where((s) => s.startsWith('gpc.') && !starterVowels.contains(s) && i.practiced(s)).length;

const _mathCore = [
  'math.nombres_10',
  'math.denombrer_10',
  'math.quantite_10',
  'math.comparer_10',
  'math.suite_10',
  'math.decomposer_10',
  'math.addition_10',
  'math.soustraction_10',
  'math.probleme_10',
  'math.monnaie',
  'math.nombres_20',
  'math.comparer_20',
  'math.complements_10',
  'math.addition_20',
  'math.soustraction_20',
  'math.doubles',
  'math.nombres_100',
  'math.comparer_100',
  'math.addition_100',
  'math.soustraction_100',
  'math.probleme_20',
  'math.multiplication',
  'math.nombres_1000',
];

final List<StoryWorld> storyWorlds = [
  StoryWorld(
    id: 'jardin',
    name: 'Jardin des lettres',
    activities: const ['peche_lettres', 'coffres_secrets', 'memory_mots'],
    guardian: 'Monsieur Radis',
    magicObject: 'l’arrosoir des lettres',
    magicRule: FragmentRule(
      'Maîtriser un premier son.',
      (i) => i.readingSkills.any((s) => s.startsWith('gpc.') && i.mastered(s)),
    ),
    fragments: [
      FragmentRule('Entraîner 3 sons après les voyelles de départ.', (i) => _newCorrespondences(i) >= 3),
      FragmentRule('Entraîner 8 sons après les voyelles de départ.', (i) => _newCorrespondences(i) >= 8),
    ],
  ),
  StoryWorld(
    id: 'foret',
    name: 'Forêt enchantée des sons',
    activities: const ['foret_rimes', 'dragon_sons', 'labyrinthe', 'memory_sonore'],
    guardian: 'Pistache',
    magicObject: 'la flûte des sons',
    magicRule: FragmentRule(
      'Maîtriser les rimes ou le son dans le mot.',
      (i) => i.mastered('phono.rimes') || i.mastered('phono.son_dans_mot'),
    ),
    fragments: [
      FragmentRule('Entraîner 5 sons (au moins 3 réponses chacun).', (i) => i.soundsPracticed >= 5),
      FragmentRule('Entraîner les rimes et 10 sons.', (i) => i.practiced('phono.rimes') && i.soundsPracticed >= 10),
    ],
  ),
  StoryWorld(
    id: 'gare',
    name: 'Gare des syllabes',
    activities: const ['train_syllabes', 'bulles', 'mot_disparu'],
    guardian: 'Chef Tchou-Tchou',
    magicObject: 'le sifflet d’or',
    magicRule: FragmentRule('Maîtriser la syllabe manquante.', (i) => i.mastered('write.syllabe_manquante')),
    fragments: [
      FragmentRule(
        'Atteindre les syllabes inversées (3 consonnes connues).',
        (i) => i.allowedStructures.contains('struct.vc'),
      ),
      FragmentRule(
        'Atteindre les syllabes fermées (6 consonnes connues) et terminer 5 activités de la gare.',
        (i) => i.allowedStructures.contains('struct.cvc') && i.count('world_gare') >= 5,
      ),
    ],
  ),
  StoryWorld(
    id: 'academie',
    name: 'Académie de magie de l’écriture',
    activities: const ['baguette_tracer', 'dictee_fee', 'atelier_lettres', 'puzzle_phrases'],
    guardian: 'la fée Virgule',
    magicObject: 'la plume d’étoile',
    magicRule: FragmentRule('Maîtriser l’écriture d’une syllabe.', (i) => i.mastered('write.encode_syllabe')),
    fragments: [
      FragmentRule('Entraîner le tracé des capitales.', (i) => i.practiced('write.trace_capitales')),
      FragmentRule(
        'Entraîner le tracé en script et écrire 10 mots avec les lettres mobiles.',
        (i) => i.practiced('write.trace_script') && i.count('written') >= 10,
      ),
    ],
  ),
  StoryWorld(
    id: 'bibliotheque',
    name: 'Bibliothèque enchantée',
    activities: const ['histoires', 'livre_phrases', 'chronologie'],
    guardian: 'Plume',
    magicObject: 'le marque-page lumineux',
    magicRule: FragmentRule('Maîtriser la compréhension orale.', (i) => i.mastered('comp.orale')),
    fragments: [
      FragmentRule('Terminer 3 histoires.', (i) => i.count('stories') >= 3),
      FragmentRule(
        'Entraîner la compréhension orale et la chronologie.',
        (i) => i.practiced('comp.orale') && i.practiced('comp.chronologie'),
      ),
    ],
  ),
  StoryWorld(
    id: 'village',
    name: 'Village des mathématiques',
    activities: const ['panier_pommes', 'marchand', 'pont_calculs', 'escaliers', 'nombres_chateau'],
    guardian: 'Madame Pomme',
    magicObject: 'la bourse enchantée',
    magicRule: FragmentRule(
      'Maîtriser les quantités jusqu’à 10 ou la monnaie.',
      (i) => i.mastered('math.quantite_10') || i.mastered('math.monnaie'),
    ),
    fragments: [
      FragmentRule('Entraîner 3 compétences de calcul ou de nombres.', (i) => _mathCore.where(i.practiced).length >= 3),
      FragmentRule('Entraîner 6 compétences de calcul ou de nombres.', (i) => _mathCore.where(i.practiced).length >= 6),
    ],
  ),
  StoryWorld(
    id: 'grotte',
    name: 'Grotte des énigmes',
    activities: const ['puzzle_geo', 'jardin_suites', 'detective'],
    guardian: 'Lumi',
    magicObject: 'la lanterne de cristal',
    magicRule: FragmentRule('Maîtriser les suites logiques.', (i) => i.mastered('math.motifs')),
    fragments: [
      FragmentRule(
        'Entraîner les formes ou les suites logiques.',
        (i) => i.practiced('math.formes') || i.practiced('math.motifs'),
      ),
      FragmentRule(
        'Entraîner les formes et les suites, et mener 3 enquêtes du détective.',
        (i) => i.practiced('math.formes') && i.practiced('math.motifs') && i.count('act_detective') >= 3,
      ),
    ],
  ),
  StoryWorld(
    id: 'ile',
    name: 'Île aux trésors',
    activities: const ['chasse_tresor'],
    guardian: 'Pinçon',
    magicObject: 'la boussole-étoile',
    magicRule: FragmentRule('Maîtriser le premier son des mots.', (i) => i.mastered('phono.attaque')),
    fragments: [
      FragmentRule('Entraîner le découpage en syllabes.', (i) => i.practiced('phono.syllabes')),
      FragmentRule('Réussir une révision pour 5 compétences.', (i) => i.reviewedSkills >= 5),
    ],
  ),
];

StoryWorld? worldById(String id) {
  for (final w in storyWorlds) {
    if (w.id == id) return w;
  }
  return null;
}

/// Monde d'une activité (null pour le château, le palais, la tour).
StoryWorld? worldOfActivity(String activityId) {
  for (final w in storyWorlds) {
    if (w.activities.contains(activityId)) return w;
  }
  return null;
}

/// Étapes du réveil de Zakaria.
enum TowerStage { t0, t1, t2, t3, awake }

TowerStage towerStageFor(int keys) => switch (keys) {
  >= 8 => TowerStage.awake,
  >= 6 => TowerStage.t3,
  >= 4 => TowerStage.t2,
  >= 2 => TowerStage.t1,
  _ => TowerStage.t0,
};

String towerStageLabel(TowerStage s) => switch (s) {
  TowerStage.t0 => 'Zakaria dort profondément dans sa bulle de cristal.',
  TowerStage.t1 => 'La bulle s’éclaircit : on voit le sourire de Zakaria.',
  TowerStage.t2 => 'Zakaria parle en rêvant.',
  TowerStage.t3 => 'Zakaria a ouvert un œil : il est presque réveillé.',
  TowerStage.awake => 'Zakaria est réveillé !',
};

/// Événement narratif à mettre en scène (S10, S11, S12–S14, S15, S16).
sealed class StoryEvent {
  const StoryEvent(this.world);
  final String? world;
}

class FragmentFound extends StoryEvent {
  const FragmentFound(String super.world, this.index);
  final int index; // 1..3
}

class KeyObtained extends StoryEvent {
  const KeyObtained(String super.world, {this.gifted = false});

  /// Clé offerte parce que le monde est désactivé par le parent.
  final bool gifted;
}

class TowerStageChanged extends StoryEvent {
  const TowerStageChanged(this.stage) : super(null);
  final TowerStage stage;
}

class MagicObjectFound extends StoryEvent {
  const MagicObjectFound(String super.world);
}

/// État mémorisé de l'aventure. Uniquement croissant.
class StoryState {
  StoryState({Set<String>? fragments, Set<String>? magic, Set<String>? gifted, Set<String>? scenes})
    : fragments = fragments ?? {},
      magic = magic ?? {},
      gifted = gifted ?? {},
      scenes = scenes ?? {};

  /// Fragments gagnés : `<monde>.<1..3>`.
  final Set<String> fragments;

  /// Mondes dont l'objet magique est gagné.
  final Set<String> magic;

  /// Mondes dont la clé a été offerte.
  final Set<String> gifted;

  /// Scènes déjà vues (S00, S01…), pour « Revoir l'histoire ».
  final Set<String> scenes;

  int fragmentsOf(String world) => gifted.contains(world) ? 3 : fragments.where((f) => f.startsWith('$world.')).length;
  bool hasKey(String world) => fragmentsOf(world) >= 3;
  int get keys => storyWorlds.where((w) => hasKey(w.id)).length;
  TowerStage get stage => towerStageFor(keys);

  Map<String, dynamic> toJson() => {
    'fragments': fragments.toList()..sort(),
    'magic': magic.toList()..sort(),
    'gifted': gifted.toList()..sort(),
    'scenes': scenes.toList()..sort(),
  };

  factory StoryState.fromJson(Object? j) {
    if (j is! Map) return StoryState();
    Set<String> set(Object? v) => {
      for (final x in (v is List ? v : const []))
        if (x is String) x,
    };
    return StoryState(
      fragments: set(j['fragments']),
      magic: set(j['magic']),
      gifted: set(j['gifted']),
      scenes: set(j['scenes']),
    );
  }
}

/// Met l'état à jour et retourne les événements, dans l'ordre où les
/// mettre en scène.
List<StoryEvent> updateStory(StoryState state, StoryInputs inputs) {
  final events = <StoryEvent>[];
  final stageBefore = state.stage;
  for (final w in storyWorlds) {
    final hadKey = state.hasKey(w.id);
    if (!hadKey && inputs.disabledWorlds.contains(w.id)) {
      state.gifted.add(w.id);
      events.add(KeyObtained(w.id, gifted: true));
      continue;
    }
    // Les fragments arrivent dans l'ordre : le 2 avant le 3.
    final rules = w.allFragments;
    for (var n = 1; n <= rules.length; n++) {
      final key = '${w.id}.$n';
      if (state.fragments.contains(key)) continue;
      if (!rules[n - 1].met(inputs)) break;
      state.fragments.add(key);
      events.add(FragmentFound(w.id, n));
    }
    if (!hadKey && state.hasKey(w.id)) events.add(KeyObtained(w.id));
    if (!state.magic.contains(w.id) && w.magicRule.met(inputs)) {
      state.magic.add(w.id);
      events.add(MagicObjectFound(w.id));
    }
  }
  final stageAfter = state.stage;
  if (stageAfter.index > stageBefore.index) events.add(TowerStageChanged(stageAfter));
  return events;
}

/// Résumé pour l'espace parents.
@immutable
class StoryWorldReport {
  const StoryWorldReport(this.world, this.fragments, this.hasKey, this.gifted, this.magic);
  final StoryWorld world;

  /// (explication, gagné ?)
  final List<(String, bool)> fragments;
  final bool hasKey, gifted, magic;
}

List<StoryWorldReport> storyReport(StoryState s) => [
  for (final w in storyWorlds)
    StoryWorldReport(
      w,
      [
        for (final (n, r) in w.allFragments.indexed)
          (r.explanation, s.gifted.contains(w.id) || s.fragments.contains('${w.id}.${n + 1}')),
      ],
      s.hasKey(w.id),
      s.gifted.contains(w.id),
      s.magic.contains(w.id),
    ),
];
