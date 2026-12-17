/// Catalogue des activités : chaque activité associe une mécanique de jeu
/// (moteur mutualisé), un habillage, des compétences compatibles et un
/// générateur d'exercices. La compétence est choisie par le moteur adaptatif.
library;

import '../core/pedagogy/adaptive_engine.dart';
import '../core/pedagogy/curriculum.dart';
import '../core/pedagogy/exercise.dart';
import '../core/pedagogy/generators/comprehension_generators.dart';
import '../core/pedagogy/generators/gen_context.dart';
import '../core/pedagogy/generators/math_generators.dart';
import '../core/pedagogy/generators/reading_generators.dart';
import '../core/pedagogy/generators/writing_generators.dart';

/// Mécaniques réellement distinctes (moteurs de jeu).
enum Mechanic {
  choice('Toucher la bonne réponse'),
  order('Glisser et ranger dans l’ordre'),
  pairs('Retourner et associer des cartes'),
  sort('Trier dans des paniers'),
  trace('Tracer au doigt'),
  quantity('Manipuler des objets et des pièces'),
  maze('Trouver son chemin'),
  shapes('Emboîter des formes'),
  story('Écouter ou lire une histoire'),
  instructions('Suivre des consignes');

  final String label;
  const Mechanic(this.label);
}

/// Habillage visuel d'une mécanique.
enum Skin {
  plain,
  fishing,
  bubbles,
  chests,
  treasure,
  bells,
  forest,
  bridge,
  detective,
  garden,
  book,
  train,
  letters,
  sentence,
  stairs,
  events,
  basket,
  merchant,
  dragon,
  cards,
  wand,
  maze,
  puzzle,
  story,
  queen,
}

class ActivityDef {
  final String id;
  final String title;
  final Domain domain;
  final Mechanic mechanic;
  final Skin skin;
  final String pedagogy; // intérêt pédagogique (affiché aux parents)
  final String intro; // explication des règles par Luna
  final String scene; // décor (clé de scène)
  final String icon; // PropKind
  final int rounds;
  final List<String> Function(AdaptiveEngine e, {required bool parentReadAloud}) candidates;
  final Exercise Function(GenContext ctx, String skill, int difficulty, {required bool parentReadAloud}) generate;

  const ActivityDef({
    required this.id,
    required this.title,
    required this.domain,
    required this.mechanic,
    required this.skin,
    required this.pedagogy,
    required this.intro,
    required this.scene,
    required this.icon,
    this.rounds = 5,
    required this.candidates,
    required this.generate,
  });
}

// ------------------------------------------------------------- candidats

List<String> _readingSkills(AdaptiveEngine e, {bool vowelsOk = true, bool needIpa = true}) => [
  for (final s in e.unlockedSkills(kinds: {SkillKind.gpc, SkillKind.rule}))
    if ((!needIpa || s.ipa.isNotEmpty) &&
        (vowelsOk || !e.curriculum.units.values.any((u) => u.skill == s.id && u.type.name == 'vowel')))
      s.id,
];

List<String> _soundSkills(AdaptiveEngine e) {
  // Sons qu'on peut entendre (pas les règles muettes), avec des mots illustrés.
  final out = <String>[];
  for (final s in e.unlockedSkills(kinds: {SkillKind.gpc, SkillKind.rule})) {
    if (s.ipa.isEmpty) continue;
    final n = e.bank.words.where((w) => w.picture != null && w.decomposition.requiredSkills.contains(s.id)).length;
    if (n >= 3) out.add(s.id);
  }
  return out;
}

List<String> Function(AdaptiveEngine, {required bool parentReadAloud}) _fixed(List<String> ids) =>
    (e, {required parentReadAloud}) => [
      for (final id in ids)
        if (e.unlockedSkills().any((s) => s.id == id)) id,
    ];

List<String> _mathFor(AdaptiveEngine e, Set<String> mechanics) {
  final unlocked = e.unlockedSkills(kinds: {SkillKind.math}).map((s) => s.id).toSet();
  return {
    for (final t in mathTemplates)
      if (unlocked.contains(t.skill) && t.mechanics.intersection(mechanics).isNotEmpty) t.skill,
  }.toList();
}

Exercise _math(GenContext ctx, String skill, int difficulty, Set<String> mechanics) {
  final ts = mathTemplates.where((t) => t.skill == skill && t.mechanics.intersection(mechanics).isNotEmpty).toList();
  if (ts.isEmpty) throw GenerationException('Pas de modèle $skill pour $mechanics');
  return ctx.pickOne(ts).generate(ctx, difficulty);
}

// -------------------------------------------------------------- catalogue

final List<ActivityDef> activities = [
  ActivityDef(
    id: 'peche_lettres',
    title: 'La pêche aux lettres',
    domain: Domain.lecture,
    mechanic: Mechanic.choice,
    skin: Skin.fishing,
    pedagogy: 'Associer un son entendu à sa graphie (correspondance phonème-graphème).',
    intro: 'Des poissons portent des lettres. Écoute le son, puis pêche le poisson qui l’écrit.',
    scene: 'sea',
    icon: 'fish',
    candidates: (e, {required parentReadAloud}) => _readingSkills(e),
    generate: (ctx, s, d, {required parentReadAloud}) => letterForSound(ctx, s, d),
  ),
  ActivityDef(
    id: 'bulles',
    title: 'Les bulles magiques',
    domain: Domain.lecture,
    mechanic: Mechanic.choice,
    skin: Skin.bubbles,
    pedagogy: 'Reconnaître une syllabe entendue parmi des syllabes écrites proches (fusion).',
    intro: 'Des bulles s’envolent. Écoute la syllabe et éclate la bulle qui l’écrit.',
    scene: 'sky',
    icon: 'bubble',
    candidates: (e, {required parentReadAloud}) => [
      for (final s in _readingSkills(e))
        if (e.bank.syllables.any((y) => y.decomposition.requiredSkills.contains(s))) s,
    ],
    generate: (ctx, s, d, {required parentReadAloud}) => syllableHeard(ctx, s, d),
  ),
  ActivityDef(
    id: 'train_syllabes',
    title: 'Le train des syllabes',
    domain: Domain.lecture,
    mechanic: Mechanic.order,
    skin: Skin.train,
    pedagogy: 'Assembler les syllabes écrites d’un mot entendu, dans l’ordre.',
    intro: 'Accroche les wagons dans le bon ordre pour former le mot que je dis.',
    scene: 'garden',
    icon: 'locomotive',
    candidates: (e, {required parentReadAloud}) => _readingSkills(e, needIpa: false),
    generate: (ctx, s, d, {required parentReadAloud}) => syllableTrain(ctx, s, d),
  ),
  ActivityDef(
    id: 'memory_mots',
    title: 'Le memory des mots',
    domain: Domain.lecture,
    mechanic: Mechanic.pairs,
    skin: Skin.cards,
    pedagogy: 'Lire des mots et les associer à leur image ; mémoire de travail.',
    intro: 'Retourne deux cartes. Si le mot et l’image vont ensemble, tu gagnes la paire.',
    scene: 'castle',
    icon: 'book',
    rounds: 2,
    candidates: (e, {required parentReadAloud}) => _readingSkills(e, needIpa: false),
    generate: (ctx, s, d, {required parentReadAloud}) => wordMemory(ctx, s, d),
  ),
  ActivityDef(
    id: 'mot_disparu',
    title: 'Le mot disparu',
    domain: Domain.ecriture,
    mechanic: Mechanic.choice,
    skin: Skin.book,
    pedagogy: 'Retrouver la syllabe manquante d’un mot : segmentation et encodage.',
    intro: 'Un morceau du mot s’est envolé. Retrouve la syllabe qui manque.',
    scene: 'library',
    icon: 'feather',
    candidates: (e, {required parentReadAloud}) => _readingSkills(e, needIpa: false),
    generate: (ctx, s, d, {required parentReadAloud}) => missingSyllable(ctx, s, d),
  ),
  ActivityDef(
    id: 'dragon_sons',
    title: 'Le dragon des sons',
    domain: Domain.phonologie,
    mechanic: Mechanic.sort,
    skin: Skin.dragon,
    pedagogy: 'Discrimination auditive : trier les mots selon qu’on entend un son ou non.',
    intro: 'Le dragon gourmand ne mange que les mots où l’on entend le son du jour.',
    scene: 'cave',
    icon: 'dragon',
    rounds: 3,
    candidates: (e, {required parentReadAloud}) => _soundSkills(e),
    generate: (ctx, s, d, {required parentReadAloud}) => soundSort(ctx, s, d),
  ),
  ActivityDef(
    id: 'foret_rimes',
    title: 'La forêt des rimes',
    domain: Domain.phonologie,
    mechanic: Mechanic.choice,
    skin: Skin.forest,
    pedagogy: 'Conscience phonologique : repérer les mots qui finissent pareil.',
    intro: 'Dans la forêt, les mots qui riment sont amis. Trouve l’ami de chaque mot.',
    scene: 'forest',
    icon: 'tree',
    candidates: _fixed(['phono.rimes']),
    generate: (ctx, s, d, {required parentReadAloud}) => rhyme(ctx, s, d),
  ),
  ActivityDef(
    id: 'labyrinthe',
    title: 'Le labyrinthe des mots',
    domain: Domain.phonologie,
    mechanic: Mechanic.maze,
    skin: Skin.maze,
    pedagogy: 'Entendre un son dans des mots pour avancer : écoute active et attention.',
    intro: 'Pour sortir du labyrinthe, marche seulement sur les mots qui contiennent le son.',
    scene: 'garden',
    icon: 'mapPin',
    rounds: 2,
    candidates: (e, {required parentReadAloud}) => _soundSkills(e),
    generate: (ctx, s, d, {required parentReadAloud}) => wordMaze(ctx, s, d),
  ),
  ActivityDef(
    id: 'chasse_tresor',
    title: 'La chasse au trésor',
    domain: Domain.phonologie,
    mechanic: Mechanic.choice,
    skin: Skin.treasure,
    pedagogy: 'Identifier le premier son d’un mot et compter les syllabes orales.',
    intro: 'Chaque indice cache un son. Trouve le bon son pour avancer vers le trésor.',
    scene: 'island',
    icon: 'chestClosed',
    candidates: (e, {required parentReadAloud}) => [..._soundSkills(e), 'phono.syllabes'],
    generate: (ctx, s, d, {required parentReadAloud}) =>
        s == 'phono.syllabes' ? syllableCount(ctx, d) : firstSound(ctx, s, d),
  ),
  ActivityDef(
    id: 'coffres_secrets',
    title: 'Les coffres secrets',
    domain: Domain.lecture,
    mechanic: Mechanic.choice,
    skin: Skin.chests,
    pedagogy: 'Lecture autonome de mots déchiffrables, sans image ni aide audio, puis association à l’image.',
    intro: 'Lis le mot écrit sur le coffre, puis ouvre le coffre qui cache la bonne image.',
    scene: 'castle',
    icon: 'chestOpen',
    candidates: (e, {required parentReadAloud}) => _readingSkills(e, needIpa: false),
    generate: (ctx, s, d, {required parentReadAloud}) => readWordPickPicture(ctx, s, d),
  ),
  ActivityDef(
    id: 'mots_magiques',
    title: 'La lecture des mots magiques',
    domain: Domain.lecture,
    mechanic: Mechanic.choice,
    skin: Skin.bells,
    pedagogy: 'Décodage pur sur pseudo-mots (impossibles à deviner) ; lecture à voix haute validée par un adulte.',
    intro: 'Les mots magiques n’existent que dans le royaume. Lis-les, puis trouve la cloche qui les dit.',
    scene: 'tower',
    icon: 'bell',
    candidates: (e, {required parentReadAloud}) => _readingSkills(e, needIpa: false),
    generate: (ctx, s, d, {required parentReadAloud}) {
      final r = ctx.rng.nextDouble();
      if (parentReadAloud && r < 0.3) return readAloud(ctx, s, d);
      return readAndListen(ctx, s, d, pseudo: r < 0.75);
    },
  ),
  ActivityDef(
    id: 'baguette_tracer',
    title: 'La baguette magique',
    domain: Domain.ecriture,
    mechanic: Mechanic.trace,
    skin: Skin.wand,
    pedagogy: 'Sens et ordre du tracé des lettres (capitales, script, cursive) ; à prolonger au crayon.',
    intro: 'Regarde ma baguette tracer la lettre, puis trace-la avec ton doigt en partant du point vert.',
    scene: 'tower',
    icon: 'wand',
    rounds: 4,
    candidates: _fixed(['write.trace_capitales', 'write.trace_script', 'write.trace_cursive']),
    generate: (ctx, s, d, {required parentReadAloud}) => traceLetter(ctx, s, d),
  ),
  ActivityDef(
    id: 'dictee_fee',
    title: 'La dictée de la fée',
    domain: Domain.ecriture,
    mechanic: Mechanic.order,
    skin: Skin.letters,
    pedagogy: 'Encodage : écrire des syllabes puis des mots entendus avec des lettres mobiles.',
    intro: 'La fée dit une syllabe ou un mot. Écris-le avec les lettres magiques.',
    scene: 'garden',
    icon: 'wand',
    candidates: (e, {required parentReadAloud}) => _readingSkills(e, needIpa: false),
    generate: (ctx, s, d, {required parentReadAloud}) => dictation(ctx, s, d, syllable: d == 1),
  ),
  ActivityDef(
    id: 'atelier_lettres',
    title: 'L’atelier des lettres mobiles',
    domain: Domain.ecriture,
    mechanic: Mechanic.order,
    skin: Skin.letters,
    pedagogy: 'Copier puis construire des mots avec des lettres mobiles ; assemblage de mots.',
    intro: 'Dans l’atelier, construis le mot avec les lettres. Regarde bien le modèle.',
    scene: 'library',
    icon: 'key',
    candidates: (e, {required parentReadAloud}) => _readingSkills(e, needIpa: false),
    generate: (ctx, s, d, {required parentReadAloud}) =>
        d >= 3 ? dictation(ctx, s, d, syllable: false) : copyWord(ctx, d),
  ),
  ActivityDef(
    id: 'puzzle_phrases',
    title: 'Le puzzle des phrases',
    domain: Domain.ecriture,
    mechanic: Mechanic.order,
    skin: Skin.sentence,
    pedagogy: 'Reconstituer une phrase entendue : ordre des mots, majuscule, point.',
    intro: 'Les mots de la phrase se sont mélangés. Remets-les dans l’ordre.',
    scene: 'library',
    icon: 'book',
    candidates: _fixed(['write.phrase']),
    generate: (ctx, s, d, {required parentReadAloud}) => sentencePuzzle(ctx, d),
  ),
  ActivityDef(
    id: 'livre_phrases',
    title: 'Le livre des phrases',
    domain: Domain.comprehension,
    mechanic: Mechanic.choice,
    skin: Skin.book,
    pedagogy: 'Lire une phrase seule et répondre à une question : compréhension écrite.',
    intro: 'Lis la phrase du livre magique, puis réponds à ma question.',
    scene: 'library',
    icon: 'book',
    candidates: _fixed(['comp.phrase']),
    generate: (ctx, s, d, {required parentReadAloud}) => readSentence(ctx, d),
  ),
  ActivityDef(
    id: 'panier_pommes',
    title: 'Le panier de pommes',
    domain: Domain.maths,
    mechanic: Mechanic.quantity,
    skin: Skin.basket,
    pedagogy: 'Associer nombre et quantité, ajouter, retirer, compléter à 10.',
    intro: 'Mets dans le panier exactement le nombre de pommes demandé.',
    scene: 'garden',
    icon: 'apple',
    candidates: (e, {required parentReadAloud}) => _mathFor(e, {'basket'}),
    generate: (ctx, s, d, {required parentReadAloud}) => _math(ctx, s, d, {'basket'}),
  ),
  ActivityDef(
    id: 'marchand',
    title: 'Le marchand du château',
    domain: Domain.maths,
    mechanic: Mechanic.quantity,
    skin: Skin.merchant,
    pedagogy: 'Payer avec des pièces de 1, 2 et 5 : décompositions et calcul.',
    intro: 'Le marchand vend des trésors. Donne-lui juste le bon nombre d’étoiles.',
    scene: 'village',
    icon: 'coin5',
    candidates: (e, {required parentReadAloud}) => _mathFor(e, {'merchant'}),
    generate: (ctx, s, d, {required parentReadAloud}) => _math(ctx, s, d, {'merchant'}),
  ),
  ActivityDef(
    id: 'escaliers',
    title: 'Les escaliers numériques',
    domain: Domain.maths,
    mechanic: Mechanic.order,
    skin: Skin.stairs,
    pedagogy: 'Ranger les nombres dans l’ordre : suite numérique, comparaison.',
    intro: 'Pose les marches dans l’ordre, du plus petit au plus grand, pour monter à la tour.',
    scene: 'tower',
    icon: 'stairStep',
    candidates: (e, {required parentReadAloud}) => _mathFor(e, {'stairs'}),
    generate: (ctx, s, d, {required parentReadAloud}) => _math(ctx, s, d, {'stairs'}),
  ),
  ActivityDef(
    id: 'pont_calculs',
    title: 'Le pont des calculs',
    domain: Domain.maths,
    mechanic: Mechanic.choice,
    skin: Skin.bridge,
    pedagogy: 'Additions et soustractions : choisir la planche qui porte le bon résultat.',
    intro: 'Le pont a perdu une planche. Choisis celle qui porte le bon résultat.',
    scene: 'river',
    icon: 'bridgePlank',
    candidates: (e, {required parentReadAloud}) => _mathFor(e, {'bridge'}).isNotEmpty
        ? [
            ..._mathFor(e, {'bridge'}),
            ..._mathFor(e, {'choice'}).where(
              (s) =>
                  s.contains('addition') ||
                  s.contains('soustraction') ||
                  s.contains('complements') ||
                  s.contains('doubles'),
            ),
          ]
        : _mathFor(e, {'choice'}).where((s) => s.contains('addition') || s.contains('decomposer')).toList(),
    generate: (ctx, s, d, {required parentReadAloud}) {
      final hasBridge = mathTemplates.any((t) => t.skill == s && t.mechanics.contains('bridge'));
      return _math(ctx, s, d, hasBridge ? {'bridge'} : {'choice'});
    },
  ),
  ActivityDef(
    id: 'nombres_chateau',
    title: 'Les nombres du château',
    domain: Domain.maths,
    mechanic: Mechanic.choice,
    skin: Skin.plain,
    pedagogy: 'Reconnaître, dénombrer, comparer les nombres ; problèmes illustrés.',
    intro: 'Les gardes du château comptent leurs trésors. Aide-les !',
    scene: 'castle',
    icon: 'star',
    candidates: (e, {required parentReadAloud}) => [
      for (final s in _mathFor(e, {'choice', 'story_problem'}))
        if (!s.startsWith('math.formes') && !s.startsWith('math.motifs')) s,
    ],
    generate: (ctx, s, d, {required parentReadAloud}) => _math(ctx, s, d, {'choice', 'story_problem'}),
  ),
  ActivityDef(
    id: 'puzzle_geo',
    title: 'Le puzzle géométrique',
    domain: Domain.maths,
    mechanic: Mechanic.shapes,
    skin: Skin.puzzle,
    pedagogy: 'Reconnaître et nommer les formes ; composer une figure.',
    intro: 'Place chaque forme dans son ombre pour construire le dessin.',
    scene: 'castle',
    icon: 'castleSmall',
    rounds: 3,
    candidates: _fixed(['math.formes']),
    generate: (ctx, s, d, {required parentReadAloud}) =>
        ctx.rng.nextBool() ? _math(ctx, s, d, {'shapes'}) : _math(ctx, s, d, {'choice'}),
  ),
  ActivityDef(
    id: 'jardin_suites',
    title: 'Le jardin des suites logiques',
    domain: Domain.maths,
    mechanic: Mechanic.choice,
    skin: Skin.garden,
    pedagogy: 'Repérer une régularité et compléter une suite logique.',
    intro: 'Les fleurs du jardin suivent une règle. Trouve ce qui vient ensuite.',
    scene: 'garden',
    icon: 'flower',
    candidates: _fixed(['math.motifs']),
    generate: (ctx, s, d, {required parentReadAloud}) => _math(ctx, s, d, {'pattern'}),
  ),
  ActivityDef(
    id: 'detective',
    title: 'Le détective magique',
    domain: Domain.phonologie,
    mechanic: Mechanic.choice,
    skin: Skin.detective,
    pedagogy: 'Discrimination auditive fine entre sons proches (f/v, ch/j, on/an…).',
    intro: 'Prends ta loupe de détective : écoute deux sons et dis s’ils sont pareils.',
    scene: 'village',
    icon: 'magnifier',
    candidates: (e, {required parentReadAloud}) => [
      for (final s in _readingSkills(e))
        if (e.curriculum.skill(s).confusables.isNotEmpty) s,
    ],
    generate: (ctx, s, d, {required parentReadAloud}) =>
        d >= 2 && ctx.rng.nextBool() ? wordWithSound(ctx, s, d) : sameOrDifferent(ctx, s, d),
  ),
  ActivityDef(
    id: 'memory_sonore',
    title: 'Le memory sonore',
    domain: Domain.phonologie,
    mechanic: Mechanic.pairs,
    skin: Skin.cards,
    pedagogy: 'Mémoire auditive : associer deux mots qui ont le même son.',
    intro: 'Écoute les cartes et retrouve les deux mots qui chantent le même son.',
    scene: 'castle',
    icon: 'bell',
    rounds: 2,
    candidates: (e, {required parentReadAloud}) => _soundSkills(e),
    generate: (ctx, s, d, {required parentReadAloud}) => soundMemory(ctx, s, d),
  ),
  ActivityDef(
    id: 'histoires',
    title: 'Les histoires interactives',
    domain: Domain.comprehension,
    mechanic: Mechanic.story,
    skin: Skin.story,
    pedagogy: 'Compréhension orale et écrite : histoires racontées ou à lire, questions, chronologie.',
    intro: 'Installe-toi bien : je vais te raconter une histoire, puis je te poserai des questions.',
    scene: 'library',
    icon: 'book',
    rounds: 1,
    candidates: _fixed(['comp.orale', 'comp.histoire_lue']),
    generate: (ctx, s, d, {required parentReadAloud}) =>
        s == 'comp.histoire_lue' ? storyRead(ctx, d) : storyListen(ctx, d),
  ),
  ActivityDef(
    id: 'ordres_reine',
    title: 'Les ordres de la reine',
    domain: Domain.comprehension,
    mechanic: Mechanic.instructions,
    skin: Skin.queen,
    pedagogy: 'Comprendre et exécuter des consignes en plusieurs étapes.',
    intro: 'La reine donne des ordres. Écoute jusqu’au bout, puis touche les objets dans l’ordre.',
    scene: 'castle',
    icon: 'crown',
    candidates: _fixed(['comp.consignes']),
    generate: (ctx, s, d, {required parentReadAloud}) => instructions(ctx, d),
  ),
  ActivityDef(
    id: 'chronologie',
    title: 'Le livre en désordre',
    domain: Domain.comprehension,
    mechanic: Mechanic.order,
    skin: Skin.events,
    pedagogy: 'Remettre les événements d’une histoire dans l’ordre chronologique.',
    intro: 'Le vent a mélangé les pages du livre. Remets les moments de l’histoire dans l’ordre.',
    scene: 'library',
    icon: 'feather',
    rounds: 3,
    candidates: _fixed(['comp.chronologie', 'comp.personnages']),
    generate: (ctx, s, d, {required parentReadAloud}) => s == 'comp.personnages' ? characters(ctx) : chronology(ctx),
  ),
];

ActivityDef? activityById(String id) {
  for (final a in activities) {
    if (a.id == id) return a;
  }
  return null;
}
