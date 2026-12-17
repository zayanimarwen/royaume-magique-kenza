/// Générateurs d'exercices de mathématiques (GS → CP → CE1).
///
/// 30 gabarits paramétrés, chacun `Exercise mXX(GenContext ctx, int difficulty)`,
/// référencés dans [mathTemplates]. Dart pur (aucun import Flutter).
///
/// Principes :
/// * difficulté 1..3 : elle change les plages de nombres, le nombre de choix
///   (2, 3, 4) et la représentation (images → chiffres) ;
/// * aucune minuterie ; réponses sans ambiguïté, une seule bonne réponse ;
/// * distracteurs plausibles (±1, ±2, chiffres inversés, ±10…), jamais
///   négatifs, jamais en double, position de la bonne réponse aléatoire ;
/// * consignes courtes, lisibles par la synthèse vocale (nombres en chiffres,
///   sauf « un / une » écrit en lettres pour accorder le genre).
///
/// ## Représentation des quantités et des calculs
/// * `Face(count: n, prop: 'apple')` : n objets dessinés ;
/// * `Face(text: '3 + 2')` : calcul écrit ; `Face(text: '7')` : nombre écrit ;
/// * `QuantityExercise.target` est le nombre FINAL d'objets (ou la somme des
///   pièces) attendu ; `initial` les objets déjà présents (soustraction :
///   initial > target, l'enfant enlève ; complément : initial < target).
/// * Monnaie : `tokens` = valeurs des pièces (1, 2, 5) ; le dessin d'une pièce
///   de valeur v est le prop `coin<v>` (`coin1`, `coin2`, `coin5`) ; `prop`
///   vaut `coin1` (pièce de référence).
///
/// ## Format des suites logiques ([m11])
/// La suite est dans `stimulus.text` : des jetons séparés par des espaces,
/// lus de gauche à droite :
/// * `prop:<PropKind>` — un objet dessiné, ex. `prop:star` ;
/// * `shape:<GeoShape>:<couleur>` — une forme colorée, ex. `shape:circle:red`
///   (couleurs : red, blue, yellow, green, purple, orange, pink) ;
/// * `?` — la case à compléter (exactement une).
///
/// Exemple : `prop:star prop:heart prop:star prop:heart prop:star ?`.
/// Les choix sont des `Face(prop: …)` ou `Face(shape: …, color: …)` qui
/// correspondent aux jetons.
library;

import '../exercise.dart';
import 'gen_context.dart';
import 'reading_generators.dart' show GenerationException;

/// Gabarit d'exercice de mathématiques.
class MathTemplate {
  final String id;
  final String skill;
  final String title;
  final Set<String> mechanics;
  final Exercise Function(GenContext, int) generate;
  const MathTemplate({
    required this.id,
    required this.skill,
    required this.title,
    required this.mechanics,
    required this.generate,
  });
}

/// Plus grand nombre pouvant apparaître dans un exercice de la compétence.
const Map<String, int> mathSkillMax = {
  'math.nombres_10': 10,
  'math.denombrer_10': 10,
  'math.quantite_10': 10,
  'math.comparer_10': 10,
  'math.suite_10': 10,
  'math.decomposer_10': 10,
  'math.formes': 10,
  'math.motifs': 10,
  'math.addition_10': 10,
  'math.soustraction_10': 10,
  'math.probleme_10': 10,
  'math.nombres_20': 20,
  'math.comparer_20': 20,
  'math.complements_10': 10,
  'math.addition_20': 20,
  'math.soustraction_20': 20,
  'math.doubles': 20,
  'math.monnaie': 20,
  'math.nombres_100': 100,
  'math.comparer_100': 100,
  'math.addition_100': 100,
  'math.soustraction_100': 100,
  'math.probleme_20': 20,
  'math.multiplication': 100,
  'math.nombres_1000': 1000,
};

const mathTemplates = <MathTemplate>[
  MathTemplate(id: 'm01', skill: 'math.nombres_10', title: 'Le nombre entendu', mechanics: {'choice'}, generate: m01),
  MathTemplate(id: 'm02', skill: 'math.denombrer_10', title: 'Compte les objets', mechanics: {'choice'}, generate: m02),
  MathTemplate(
    id: 'm03',
    skill: 'math.quantite_10',
    title: 'Remplis le panier',
    mechanics: {'quantity', 'basket'},
    generate: m03,
  ),
  // Portes d'entrée des jeux du panier et de l'escalier, ouvertes dès le
  // premier jour : construire une petite collection (1 à 5) et ranger 1, 2, 3.
  MathTemplate(
    id: 'm03a',
    skill: 'math.denombrer_10',
    title: 'Le petit panier',
    mechanics: {'quantity', 'basket'},
    generate: m03a,
  ),
  MathTemplate(
    id: 'm07a',
    skill: 'math.nombres_10',
    title: 'Le petit escalier',
    mechanics: {'order', 'stairs'},
    generate: m07a,
  ),
  MathTemplate(id: 'm04', skill: 'math.quantite_10', title: 'Le bon paquet', mechanics: {'choice'}, generate: m04),
  MathTemplate(id: 'm05', skill: 'math.comparer_10', title: 'Plus ou moins ?', mechanics: {'choice'}, generate: m05),
  MathTemplate(id: 'm06', skill: 'math.suite_10', title: 'Le voisin du nombre', mechanics: {'choice'}, generate: m06),
  MathTemplate(
    id: 'm07',
    skill: 'math.suite_10',
    title: 'L’escalier des nombres',
    mechanics: {'order', 'stairs'},
    generate: m07,
  ),
  MathTemplate(
    id: 'm08',
    skill: 'math.decomposer_10',
    title: 'Les maisons des nombres',
    mechanics: {'choice'},
    generate: m08,
  ),
  MathTemplate(
    id: 'm09',
    skill: 'math.formes',
    title: 'Les formes magiques',
    mechanics: {'choice', 'shapes'},
    generate: m09,
  ),
  MathTemplate(id: 'm10', skill: 'math.formes', title: 'Le puzzle des formes', mechanics: {'shapes'}, generate: m10),
  MathTemplate(
    id: 'm11',
    skill: 'math.motifs',
    title: 'Les colliers magiques',
    mechanics: {'choice', 'pattern'},
    generate: m11,
  ),
  MathTemplate(
    id: 'm12',
    skill: 'math.addition_10',
    title: 'Additions en images',
    mechanics: {'choice'},
    generate: m12,
  ),
  MathTemplate(
    id: 'm13',
    skill: 'math.addition_10',
    title: 'Le pont des calculs',
    mechanics: {'choice', 'bridge'},
    generate: m13,
  ),
  MathTemplate(
    id: 'm14',
    skill: 'math.soustraction_10',
    title: 'Le panier gourmand',
    mechanics: {'quantity', 'basket'},
    generate: m14,
  ),
  MathTemplate(
    id: 'm15',
    skill: 'math.probleme_10',
    title: 'Petits problèmes',
    mechanics: {'choice', 'story_problem'},
    generate: m15,
  ),
  MathTemplate(
    id: 'm16',
    skill: 'math.nombres_20',
    title: 'Les nombres jusqu’à 20',
    mechanics: {'choice'},
    generate: m16,
  ),
  MathTemplate(
    id: 'm17',
    skill: 'math.comparer_20',
    title: 'Le plus grand, le plus petit',
    mechanics: {'choice'},
    generate: m17,
  ),
  MathTemplate(
    id: 'm18',
    skill: 'math.complements_10',
    title: 'Les amoureux de 10',
    mechanics: {'choice', 'quantity', 'basket'},
    generate: m18,
  ),
  MathTemplate(
    id: 'm19',
    skill: 'math.addition_20',
    title: 'Additions jusqu’à 20',
    mechanics: {'choice'},
    generate: m19,
  ),
  MathTemplate(
    id: 'm20',
    skill: 'math.soustraction_20',
    title: 'Soustractions jusqu’à 20',
    mechanics: {'choice'},
    generate: m20,
  ),
  MathTemplate(id: 'm21', skill: 'math.doubles', title: 'Doubles et moitiés', mechanics: {'choice'}, generate: m21),
  MathTemplate(
    id: 'm22',
    skill: 'math.monnaie',
    title: 'Paie avec tes pièces',
    mechanics: {'quantity', 'merchant'},
    generate: m22,
  ),
  MathTemplate(
    id: 'm23',
    skill: 'math.monnaie',
    title: 'Au marché du royaume',
    mechanics: {'choice', 'merchant', 'story_problem'},
    generate: m23,
  ),
  MathTemplate(id: 'm24', skill: 'math.nombres_100', title: 'Dizaines et unités', mechanics: {'choice'}, generate: m24),
  MathTemplate(
    id: 'm25',
    skill: 'math.comparer_100',
    title: 'Le grand escalier',
    mechanics: {'order', 'stairs'},
    generate: m25,
  ),
  MathTemplate(
    id: 'm26',
    skill: 'math.addition_100',
    title: 'Additions jusqu’à 100',
    mechanics: {'choice', 'bridge'},
    generate: m26,
  ),
  MathTemplate(
    id: 'm27',
    skill: 'math.soustraction_100',
    title: 'Soustractions jusqu’à 100',
    mechanics: {'choice'},
    generate: m27,
  ),
  MathTemplate(
    id: 'm28',
    skill: 'math.probleme_20',
    title: 'Problèmes du royaume',
    mechanics: {'choice', 'story_problem'},
    generate: m28,
  ),
  MathTemplate(
    id: 'm29',
    skill: 'math.multiplication',
    title: 'Les paquets égaux',
    mechanics: {'choice', 'story_problem'},
    generate: m29,
  ),
  MathTemplate(
    id: 'm30',
    skill: 'math.nombres_1000',
    title: 'Les nombres jusqu’à 1000',
    mechanics: {'choice'},
    generate: m30,
  ),
];

MathTemplate mathTemplate(String id) => mathTemplates.firstWhere((t) => t.id == id);

// =================================================================== outils

int _d(int difficulty) => difficulty.clamp(1, 3);

int _between(GenContext ctx, int lo, int hi) => lo + ctx.rng.nextInt(hi - lo + 1);

/// Distracteurs numériques distincts, dans [min, max], différents de [answer].
/// Les valeurs de [prefer] passent d'abord (ordre mélangé), puis des voisins
/// proches, puis n'importe quelle valeur de la plage.
List<int> _distractors(
  GenContext ctx,
  int answer,
  int n, {
  int min = 0,
  required int max,
  Iterable<int> prefer = const [],
}) {
  final out = <int>[];
  bool ok(int v) => v >= min && v <= max && v != answer && !out.contains(v);
  for (final v in ctx.shuffled(prefer.toSet())) {
    if (out.length >= n) break;
    if (ok(v)) out.add(v);
  }
  for (final v in ctx.shuffled([answer - 1, answer + 1, answer - 2, answer + 2, answer - 3, answer + 3])) {
    if (out.length >= n) break;
    if (ok(v)) out.add(v);
  }
  var guard = 0;
  while (out.length < n && guard++ < 2000) {
    final v = _between(ctx, min, max);
    if (ok(v)) out.add(v);
  }
  if (out.length < n) throw GenerationException('Pas assez de distracteurs pour $answer');
  return out;
}

Face _num(int v) => Face(text: '$v');

List<Choice> _numberChoices(GenContext ctx, int answer, List<int> others, {Face Function(int)? face}) {
  final f = face ?? _num;
  return ctx.shuffled([Choice(f(answer), correct: true), for (final v in others) Choice(f(v))]);
}

/// Chiffres inversés d'un nombre à 2 chiffres (34 → 43), ou null.
int? _swap(int v) {
  if (v < 10 || v > 99) return null;
  final t = v ~/ 10, u = v % 10;
  if (u == 0 || t == u) return null;
  return u * 10 + t;
}

/// Objets comptables du royaume.
class _Thing {
  final String one, many, prop;
  final bool fem;
  const _Thing(this.one, this.many, this.prop, this.fem);
}

const _things = [
  _Thing('pomme', 'pommes', 'apple', true),
  _Thing('étoile', 'étoiles', 'star', true),
  _Thing('fleur', 'fleurs', 'flower', true),
  _Thing('coquillage', 'coquillages', 'shell', false),
  _Thing('bonbon', 'bonbons', 'candy', false),
  _Thing('champignon', 'champignons', 'mushroom', false),
  _Thing('papillon', 'papillons', 'butterfly', false),
  _Thing('poisson', 'poissons', 'fish', false),
  _Thing('cadeau', 'cadeaux', 'gift', false),
  _Thing('plume', 'plumes', 'feather', true),
  _Thing('feuille', 'feuilles', 'leaf', true),
  _Thing('œuf', 'œufs', 'egg', false),
  _Thing('cœur', 'cœurs', 'heart', false),
  _Thing('flocon', 'flocons', 'snowflake', false),
];

/// « 3 pommes », « une pomme » (le chiffre 1 serait lu « un » au féminin).
String _qty(int n, _Thing t) => n == 1 ? '${t.fem ? 'une' : 'un'} ${t.one}' : '$n ${t.many}';

/// « un » / « une » à la place du chiffre 1 (accord en genre à l'oral).
String _n1(int n, bool fem) => n == 1 ? (fem ? 'une' : 'un') : '$n';

/// « de pommes », « d’œufs ».
String _deMany(_Thing t) => RegExp('^[aeiouyéèêœh]').hasMatch(t.many) ? 'd’${t.many}' : 'de ${t.many}';

/// « 1 » accordé : « une dizaine », « 3 dizaines ».
String _nFem(int n, String one, String many) => n == 1 ? 'une $one' : '$n $many';

String _du(int t, int u) => '${_nFem(t, 'dizaine', 'dizaines')} et ${_nFem(u, 'unité', 'unités')}';

const _girls = ['Kenza', 'Luna', 'Mila', 'Lina', 'Marina'];

(String, String) _twoNames(GenContext ctx) {
  final l = ctx.shuffled(_girls);
  return (l[0], l[1]);
}

/// Choix numériques ; en difficulté 1, les choix montrent aussi la quantité.
Face Function(int) _numFace(int d, String prop) => d == 1 ? (int v) => Face(text: '$v', count: v, prop: prop) : _num;

// ============================================================== GS — nombres

/// m01 — Reconnaître un nombre entendu parmi des nombres écrits (0..10).
Exercise m01(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final max = d == 1 ? 5 : 10;
  final n = _between(ctx, d == 3 ? 0 : 1, max);
  final prefer = d == 1 ? [n + 2, n - 2, n + 3, n - 3] : [n + 1, n - 1, if (n == 6) 9, if (n == 9) 6, n + 2, n - 2];
  final others = _distractors(ctx, n, ctx.choicesFor(d) - 1, min: d == 1 ? 1 : 0, max: max, prefer: prefer);
  return ChoiceExercise(
    prompt: 'Écoute bien et touche le nombre $n.',
    skills: const ['math.nombres_10'],
    choices: _numberChoices(ctx, n, others),
    mode: ReadingMode.listening,
    stimulusSpeak: '$n',
    hint: 'Écoute encore le nombre et cherche-le parmi les étiquettes.',
    correction: 'Le nombre $n s’écrit comme ça : $n.',
  );
}

/// m02 — Dénombrer une collection dessinée.
Exercise m02(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final t = ctx.pickOne(_things);
  final n = switch (d) {
    1 => _between(ctx, 1, 5),
    2 => _between(ctx, 2, 8),
    _ => _between(ctx, 4, 10),
  };
  final others = _distractors(ctx, n, ctx.choicesFor(d) - 1, min: 1, max: 10, prefer: [n + 1, n - 1]);
  return ChoiceExercise(
    prompt: 'Compte les ${t.many}. Combien y en a-t-il ?',
    skills: const ['math.denombrer_10'],
    choices: _numberChoices(ctx, n, others),
    stimulus: Face(count: n, prop: t.prop),
    hint: 'Touche chaque ${t.one} une seule fois en comptant.',
    correction: 'Il y en a $n.',
  );
}

/// m03 — Mettre N objets dans le panier.
Exercise m03(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final t = ctx.pickOne(_things);
  final n = switch (d) {
    1 => _between(ctx, 1, 5),
    2 => _between(ctx, 3, 8),
    _ => _between(ctx, 5, 10),
  };
  return QuantityExercise(
    prompt: 'Mets ${_qty(n, t)} dans le panier.',
    skills: const ['math.quantite_10'],
    target: n,
    prop: t.prop,
    tokens: const [1],
    maxObjects: 10,
    stimulus: Face(text: '$n'),
    hint: 'Compte à voix haute chaque ${t.one} que tu poses.',
    correction: 'Il fallait ${_qty(n, t)}.',
  );
}

/// m03a — Le petit panier : 1 à 5 objets, compté pour le dénombrement.
Exercise m03a(GenContext ctx, int difficulty) {
  final t = ctx.pickOne(_things);
  final n = _between(ctx, 1, difficulty <= 1 ? 3 : 5);
  return QuantityExercise(
    prompt: 'Mets ${_qty(n, t)} dans le panier.',
    skills: const ['math.denombrer_10'],
    target: n,
    prop: t.prop,
    tokens: const [1],
    maxObjects: 6,
    stimulus: Face(text: '$n'),
    hint: 'Compte à voix haute chaque ${t.one} que tu poses.',
    correction: 'Il fallait ${_qty(n, t)}.',
  );
}

/// m04 — Associer un nombre écrit à la bonne collection.
Exercise m04(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final t = ctx.pickOne(_things);
  final n = switch (d) {
    1 => _between(ctx, 1, 5),
    2 => _between(ctx, 1, 8),
    _ => _between(ctx, 3, 10),
  };
  final prefer = d == 1 ? [n + 2, n - 2, n + 3, n - 3] : [n + 1, n - 1];
  final others = _distractors(ctx, n, ctx.choicesFor(d) - 1, min: 1, max: 10, prefer: prefer);
  return ChoiceExercise(
    prompt: 'Touche le paquet qui a ${_qty(n, t)}.',
    skills: const ['math.quantite_10'],
    choices: _numberChoices(
      ctx,
      n,
      others,
      face: (v) => Face(count: v, prop: t.prop),
    ),
    stimulus: Face(text: '$n'),
    hint: 'Compte les ${t.many} de chaque paquet.',
    correction: 'Ce paquet a ${_qty(n, t)}.',
  );
}

/// m05 — Comparer des collections : le plus / le moins.
Exercise m05(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final t = ctx.pickOne(_things);
  final k = d == 3 ? 3 : 2;
  final counts = <int>[];
  var guard = 0;
  while (counts.length < k && guard++ < 500) {
    final v = _between(ctx, 1, d == 1 ? 7 : 10);
    final minGap = d == 1 ? 3 : 1;
    if (counts.every((c) => (c - v).abs() >= minGap)) counts.add(v);
  }
  if (counts.length < k) throw GenerationException('Collections impossibles');
  final most = d == 1 ? true : ctx.rng.nextBool();
  final answer = most ? counts.reduce((a, b) => a > b ? a : b) : counts.reduce((a, b) => a < b ? a : b);
  return ChoiceExercise(
    prompt: most ? 'Quel panier a le plus ${_deMany(t)} ?' : 'Quel panier a le moins ${_deMany(t)} ?',
    skills: const ['math.comparer_10'],
    choices: _numberChoices(
      ctx,
      answer,
      counts.where((c) => c != answer).toList(),
      face: (v) => Face(count: v, prop: t.prop),
    ),
    hint: 'Compte les ${t.many} dans chaque panier.',
    correction: 'Ce panier a ${_qty(answer, t)} : c’est ${most ? 'le plus' : 'le moins'}.',
  );
}

/// m06 — Nombre juste après / juste avant / entre deux nombres.
Exercise m06(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  late final String prompt;
  late final int answer;
  late final String stim;
  final kind = d == 1 ? 0 : (d == 2 ? ctx.rng.nextInt(2) : ctx.rng.nextInt(3));
  switch (kind) {
    case 0:
      final n = _between(ctx, d == 1 ? 1 : 0, d == 1 ? 5 : 9);
      answer = n + 1;
      prompt = 'Quel nombre vient juste après $n ?';
      stim = '$n  ?';
    case 1:
      final n = _between(ctx, 1, 10);
      answer = n - 1;
      prompt = 'Quel nombre vient juste avant $n ?';
      stim = '?  $n';
    default:
      final n = _between(ctx, 1, 9);
      answer = n;
      prompt = 'Quel nombre est entre ${n - 1} et ${n + 1} ?';
      stim = '${n - 1}  ?  ${n + 1}';
  }
  final others = _distractors(
    ctx,
    answer,
    ctx.choicesFor(d) - 1,
    max: 10,
    prefer: [answer + 1, answer - 1, answer + 2, answer - 2],
  );
  return ChoiceExercise(
    prompt: prompt,
    skills: const ['math.suite_10'],
    choices: _numberChoices(ctx, answer, others),
    stimulus: Face(text: stim),
    hint: 'Récite la comptine des nombres : 1, 2, 3…',
    correction: 'C’était $answer.',
  );
}

/// m07 — Escalier : ranger des nombres jusqu'à 10 du plus petit au plus grand.
Exercise m07(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  late final List<int> nums;
  if (d == 1) {
    final s = _between(ctx, 1, 4);
    nums = [s, s + 1, s + 2];
  } else if (d == 2) {
    final s = _between(ctx, 0, 6);
    nums = [s, s + 1, s + 2, s + 3];
  } else {
    nums = (ctx.shuffled(List.generate(11, (i) => i)).take(5).toList())..sort();
  }
  return OrderExercise(
    prompt: 'Construis l’escalier : range les marches du plus petit au plus grand nombre.',
    skills: const ['math.suite_10'],
    pieces: [for (final n in nums) Face(text: '$n', prop: 'stairStep')],
    joiner: ' ',
    hint: 'Cherche d’abord le plus petit nombre : ${nums.first}.',
    correction: 'Dans l’ordre : ${nums.join(', ')}.',
  );
}

/// m07a — Le petit escalier : 1, 2, 3 (puis jusqu'à 5), la comptine dans l'ordre.
Exercise m07a(GenContext ctx, int difficulty) {
  final nums = [for (var i = 1; i <= (difficulty <= 1 ? 3 : (difficulty == 2 ? 4 : 5)); i++) i];
  return OrderExercise(
    prompt: 'Construis l’escalier : range les marches du plus petit au plus grand nombre.',
    skills: const ['math.nombres_10'],
    pieces: [for (final n in nums) Face(text: '$n', prop: 'stairStep')],
    joiner: ' ',
    hint: 'On commence par 1, puis on compte : 1, 2, 3…',
    correction: 'Dans l’ordre : ${nums.join(', ')}.',
  );
}

/// m08 — Décomposer : « 5, c'est 3 et combien ? ».
Exercise m08(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final whole = switch (d) {
    1 => _between(ctx, 3, 5),
    2 => _between(ctx, 4, 8),
    _ => _between(ctx, 6, 10),
  };
  final a = _between(ctx, 1, whole - 1);
  final answer = whole - a;
  final others = _distractors(
    ctx,
    answer,
    ctx.choicesFor(d) - 1,
    min: d == 1 ? 1 : 0,
    max: 10,
    prefer: [answer + 1, answer - 1, whole, a],
  );
  return ChoiceExercise(
    prompt: '$whole, c’est $a et combien ?',
    skills: const ['math.decomposer_10'],
    choices: _numberChoices(ctx, answer, others, face: _numFace(d, 'star')),
    stimulus: d == 3 ? Face(text: '$whole = $a + ?') : Face(text: '$whole', count: whole, prop: 'star'),
    hint: 'Montre $whole doigts, cache-en $a : combien en reste-t-il ?',
    correction: '$whole, c’est $a et $answer.',
  );
}

// =================================================================== formes

const _shapeNames = {
  'circle': 'le rond',
  'square': 'le carré',
  'triangle': 'le triangle',
  'rectangle': 'le rectangle',
  'star': 'l’étoile',
  'heart': 'le cœur',
  'hexagon': 'l’hexagone',
  'oval': 'l’ovale',
  'diamond': 'le losange',
  'semicircle': 'le demi-cercle',
};

/// Formes proches (confusions plausibles).
const _shapeConfusables = {
  'circle': ['oval', 'semicircle'],
  'oval': ['circle', 'diamond'],
  'square': ['rectangle', 'diamond'],
  'rectangle': ['square', 'diamond'],
  'diamond': ['square', 'triangle'],
  'triangle': ['diamond', 'semicircle'],
  'hexagon': ['circle', 'diamond'],
  'semicircle': ['circle', 'oval'],
  'star': ['hexagon', 'heart'],
  'heart': ['star', 'circle'],
};

/// m09 — Reconnaître une forme nommée.
Exercise m09(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final pool = switch (d) {
    1 => ['circle', 'square', 'triangle', 'star', 'heart'],
    2 => ['circle', 'square', 'triangle', 'rectangle', 'star', 'heart', 'oval'],
    _ => _shapeNames.keys.toList(),
  };
  final target = ctx.pickOne(pool);
  final n = ctx.choicesFor(d);
  final others = <String>[];
  final candidates = [
    if (d >= 2) ...ctx.shuffled(_shapeConfusables[target]!.where(pool.contains)),
    ...ctx.shuffled(pool),
  ];
  for (final s in candidates) {
    if (others.length >= n - 1) break;
    if (s != target && !others.contains(s)) others.add(s);
  }
  final color = ctx.pickOne(_colors);
  return ChoiceExercise(
    prompt: 'Touche ${_shapeNames[target]}.',
    skills: const ['math.formes'],
    choices: ctx.shuffled([
      Choice(Face(shape: target, color: color), correct: true),
      for (final s in others) Choice(Face(shape: s, color: color)),
    ]),
    hint: switch (target) {
      'triangle' => 'Le triangle a 3 côtés.',
      'square' => 'Le carré a 4 côtés pareils.',
      'rectangle' => 'Le rectangle a 2 grands côtés et 2 petits côtés.',
      'circle' => 'Le rond est tout rond, sans coin.',
      'hexagon' => 'L’hexagone a 6 côtés.',
      'diamond' => 'Le losange ressemble à un carré penché.',
      'oval' => 'L’ovale ressemble à un œuf.',
      'semicircle' => 'Le demi-cercle, c’est la moitié d’un rond.',
      _ => 'Regarde bien chaque forme.',
    },
    correction: 'Voici ${_shapeNames[target]}.',
  );
}

const _pictureNames = {
  'castle': 'le château',
  'rocket': 'la fusée',
  'house': 'la maison',
  'tree': 'l’arbre',
  'boat': 'le bateau',
  'flower': 'la fleur',
  'robot': 'le robot',
  'unicorn': 'la licorne',
};

/// Formes de chaque dessin, des plus grandes aux détails : la difficulté
/// garde 3, 5 ou toutes les pièces.
const _pictureShapes = {
  'castle': ['rectangle', 'square', 'square', 'triangle', 'triangle', 'semicircle', 'star'],
  'rocket': ['rectangle', 'triangle', 'circle', 'triangle', 'triangle', 'star'],
  'house': ['square', 'triangle', 'rectangle', 'square', 'circle', 'heart'],
  'tree': ['rectangle', 'circle', 'oval', 'oval', 'circle', 'heart'],
  'boat': ['semicircle', 'rectangle', 'triangle', 'triangle', 'circle', 'star'],
  'flower': ['circle', 'rectangle', 'oval', 'oval', 'oval', 'oval', 'heart'],
  'robot': ['rectangle', 'square', 'circle', 'circle', 'rectangle', 'rectangle', 'hexagon'],
  'unicorn': ['oval', 'circle', 'triangle', 'rectangle', 'rectangle', 'star', 'heart'],
};

/// m10 — Puzzle de formes : composer un dessin.
Exercise m10(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final picture = ctx.pickFresh(_pictureShapes.keys.toList(), 1, (p) => 'puzzle:$p').first;
  final all = _pictureShapes[picture]!;
  final shapes = switch (d) {
    1 => all.take(3).toList(),
    2 => all.take(5).toList(),
    _ => all.toList(),
  };
  return ShapePuzzleExercise(
    prompt: 'Construis ${_pictureNames[picture]} : glisse chaque forme dans son ombre.',
    skills: const ['math.formes'],
    shapes: shapes,
    picture: picture,
    hint: 'Commence par la plus grande forme.',
  );
}

// =================================================================== motifs

const _colors = ['red', 'blue', 'yellow', 'green', 'purple', 'orange', 'pink'];
const _patternProps = [
  'star',
  'heart',
  'flower',
  'moon',
  'sun',
  'apple',
  'candy',
  'shell',
  'butterfly',
  'leaf',
  'mushroom',
];
const _patternShapes = ['circle', 'square', 'triangle', 'star', 'heart', 'diamond', 'hexagon'];

class _El {
  final String? prop, shape, color;
  const _El.prop(this.prop) : shape = null, color = null;
  const _El.shape(this.shape, this.color) : prop = null;
  String get token => prop != null ? 'prop:$prop' : 'shape:$shape:$color';
  Face get face => prop != null ? Face(prop: prop) : Face(shape: shape, color: color);
  @override
  bool operator ==(Object o) => o is _El && o.token == token;
  @override
  int get hashCode => token.hashCode;
}

/// m11 — Compléter une suite logique (format : voir l'en-tête du fichier).
Exercise m11(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  // Motif = indices des éléments distincts dans une période.
  final motif = switch (d) {
    1 => [0, 1],
    2 => ctx.pickOne(const [
      [0, 0, 1],
      [0, 1, 1],
      [0, 1, 2],
    ]),
    _ => ctx.pickOne(const [
      [0, 0, 1, 1],
      [0, 1, 2],
      [0, 1, 0, 2],
      [0, 0, 1, 2],
    ]),
  };
  final nEl = motif.reduce((a, b) => a > b ? a : b) + 1;
  final useShapes = d == 3 || (d == 2 && ctx.rng.nextBool());
  final els = <_El>[];
  if (useShapes) {
    // Difficulté 3 : même forme, couleurs différentes ou l'inverse (attention fine).
    final sameShape = d == 3 && ctx.rng.nextBool();
    final shapes = ctx.shuffled(_patternShapes);
    final colors = ctx.shuffled(_colors);
    for (var i = 0; i < nEl; i++) {
      els.add(_El.shape(sameShape ? shapes[0] : shapes[i], sameShape ? colors[i] : colors[d == 3 ? 0 : i]));
    }
  } else {
    for (final p in ctx.shuffled(_patternProps).take(nEl)) {
      els.add(_El.prop(p));
    }
  }
  final period = motif.length;
  final length = d == 1 ? 6 : period * 3;
  final seq = [for (var i = 0; i < length; i++) els[motif[i % period]]];
  // La case vide : à la fin (GS), ou n'importe où après la première période (difficulté 3).
  final gap = d == 3 ? _between(ctx, period, length - 1) : length - 1;
  final answer = seq[gap];
  final tokens = [for (var i = 0; i < length; i++) i == gap ? '?' : seq[i].token];
  final n = ctx.choicesFor(d);
  final others = <_El>[];
  for (final e in ctx.shuffled(els)) {
    if (others.length >= n - 1) break;
    if (e != answer) others.add(e);
  }
  var guard = 0;
  while (others.length < n - 1 && guard++ < 200) {
    final e = useShapes
        ? _El.shape(
            ctx.rng.nextBool() ? answer.shape : ctx.pickOne(_patternShapes),
            ctx.rng.nextBool() ? answer.color : ctx.pickOne(_colors),
          )
        : _El.prop(ctx.pickOne(_patternProps));
    if (e != answer && !others.contains(e) && !els.contains(e)) others.add(e);
  }
  if (others.length < n - 1) throw GenerationException('Motif sans distracteurs');
  return ChoiceExercise(
    prompt: 'Regarde le collier magique. Quel objet manque à la place du point d’interrogation ?',
    skills: const ['math.motifs'],
    choices: ctx.shuffled([Choice(answer.face, correct: true), for (final e in others) Choice(e.face)]),
    stimulus: Face(text: tokens.join(' ')),
    hint: 'Dis la suite à voix haute : qu’est-ce qui revient toujours ?',
    correction: 'Le collier recommence toujours de la même façon.',
  );
}

// ======================================================== additions GS / CP

/// m12 — Additions jusqu'à 10 (images puis chiffres).
Exercise m12(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final max = d == 1 ? 5 : 10;
  final s = _between(ctx, 2, max);
  final a = _between(ctx, 1, s - 1);
  final b = s - a;
  final t = ctx.pickOne(_things);
  final others = _distractors(ctx, s, ctx.choicesFor(d) - 1, min: 1, max: 10, prefer: [s + 1, s - 1, a, b]);
  return ChoiceExercise(
    prompt: 'Combien font $a + $b ?',
    skills: const ['math.addition_10'],
    choices: _numberChoices(ctx, s, others, face: _numFace(d, t.prop)),
    stimulus: Face(text: '$a + $b'),
    hint: 'Mets ${_qty(a, t)} dans ta tête, puis compte encore $b.',
    correction: '$a + $b = $s.',
  );
}

/// Calculs du pont : (texte, résultat).
(String, int) _calc(GenContext ctx, int max, bool allowMinus) {
  if (allowMinus && ctx.rng.nextBool()) {
    final x = _between(ctx, 2, max);
    final y = _between(ctx, 1, x - 1);
    return ('$x − $y', x - y);
  }
  final s = _between(ctx, 2, max);
  final x = _between(ctx, 1, s - 1);
  return ('$x + ${s - x}', s);
}

/// m13 — Pont des calculs : choisir la planche qui donne le résultat.
Exercise m13(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final max = d == 1 ? 5 : 10;
  final n = ctx.choicesFor(d);
  final planks = <(String, int)>[];
  final target = _calc(ctx, max, d == 3);
  planks.add(target);
  var guard = 0;
  while (planks.length < n && guard++ < 500) {
    final p = _calc(ctx, max, d == 3);
    // Résultat différent (sinon deux bonnes planches), et proche à partir du niveau 2.
    if (planks.any((q) => q.$2 == p.$2 || q.$1 == p.$1)) continue;
    if (d >= 2 && (p.$2 - target.$2).abs() > 3) continue;
    planks.add(p);
  }
  if (planks.length < n) throw GenerationException('Pont impossible');
  return ChoiceExercise(
    prompt: 'Pour traverser le pont, touche la planche qui fait ${target.$2}.',
    skills: const ['math.addition_10'],
    choices: ctx.shuffled([
      for (var i = 0; i < planks.length; i++)
        Choice(
          Face(text: planks[i].$1, prop: 'bridgePlank'),
          correct: i == 0,
        ),
    ]),
    stimulus: Face(text: '${target.$2}'),
    hint: 'Calcule chaque planche, une par une.',
    correction: '${target.$1} = ${target.$2}.',
  );
}

/// m14 — Soustraire en enlevant des objets du panier (jusqu'à 10).
Exercise m14(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final t = ctx.pickOne(_things);
  final start = switch (d) {
    1 => _between(ctx, 3, 5),
    2 => _between(ctx, 4, 8),
    _ => _between(ctx, 6, 10),
  };
  final remove = _between(ctx, 1, d == 1 ? 2 : start - 1);
  final left = start - remove;
  return QuantityExercise(
    prompt: 'Il y a ${_qty(start, t)} dans le panier. Enlèves-en ${_n1(remove, t.fem)}. Combien en reste-t-il ?',
    skills: const ['math.soustraction_10'],
    target: left,
    prop: t.prop,
    tokens: const [1],
    maxObjects: 10,
    initial: start,
    stimulus: d == 1 ? null : Face(text: '$start − $remove'),
    hint: 'Enlève les ${t.many} une par une en comptant jusqu’à $remove.',
    correction: '$start − $remove = $left.',
  );
}

// ================================================================ problèmes

/// Un petit problème additif ou soustractif : (énoncé, réponse, image de départ).
({String text, int answer, int start, _Thing thing}) _problem(
  GenContext ctx,
  int max, {
  bool allowSub = true,
  bool allowCompare = false,
}) {
  final t = ctx.pickOne(_things);
  final (p1, p2) = _twoNames(ctx);
  final kind = ctx.rng.nextInt(allowCompare ? 4 : (allowSub ? 2 : 1));
  switch (kind) {
    case 0:
      final s = _between(ctx, 2, max);
      final a = _between(ctx, 1, s - 1);
      final b = s - a;
      return (
        text: '$p1 a ${_qty(a, t)}. $p2 lui en donne ${_n1(b, t.fem)}. Combien ${_deMany(t)} a $p1 maintenant ?',
        answer: s,
        start: a,
        thing: t,
      );
    case 1:
      final a = _between(ctx, 2, max);
      final b = _between(ctx, 1, a - 1);
      return (
        text: '$p1 a ${_qty(a, t)}. Elle en donne ${_n1(b, t.fem)} à $p2. Combien ${_deMany(t)} lui reste-t-il ?',
        answer: a - b,
        start: a,
        thing: t,
      );
    case 2:
      final s = _between(ctx, 3, max);
      final a = _between(ctx, 1, s - 1);
      return (
        text: '$p1 a ${_qty(a, t)}. $p2 en a ${_n1(s - a, t.fem)} de plus. Combien ${_deMany(t)} a $p2 ?',
        answer: s,
        start: a,
        thing: t,
      );
    default:
      final a = _between(ctx, 3, max);
      final b = _between(ctx, 1, a - 1);
      return (
        text: '$p1 a ${_qty(a, t)}. $p2 en a ${_n1(b, t.fem)} de moins. Combien ${_deMany(t)} a $p2 ?',
        answer: a - b,
        start: a,
        thing: t,
      );
  }
}

/// m15 — Petits problèmes illustrés jusqu'à 10.
Exercise m15(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final p = _problem(ctx, d == 1 ? 5 : 10, allowSub: d >= 2);
  final others = _distractors(
    ctx,
    p.answer,
    ctx.choicesFor(d) - 1,
    min: 0,
    max: 10,
    prefer: [p.answer + 1, p.answer - 1, p.start],
  );
  return ChoiceExercise(
    prompt: p.text,
    skills: const ['math.probleme_10'],
    choices: _numberChoices(ctx, p.answer, others, face: _numFace(d, p.thing.prop)),
    stimulus: d <= 2 ? Face(count: p.start, prop: p.thing.prop) : null,
    hint: 'Tu peux dessiner les ${p.thing.many} dans ta tête ou compter sur tes doigts.',
    correction: 'La réponse est ${p.answer}.',
  );
}

// ======================================================================= CP

/// m16 — Reconnaître un nombre entendu jusqu'à 20.
Exercise m16(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final n = switch (d) {
    1 => _between(ctx, 10, 15),
    2 => _between(ctx, 0, 20),
    _ => _between(ctx, 11, 20),
  };
  final prefer = [
    n + 1,
    n - 1,
    if (n >= 10) n - 10,
    if (n < 10) n + 10,
    if (n == 12) 2,
    if (n == 16) 6,
    if (n == 17) 16,
  ];
  final others = _distractors(ctx, n, ctx.choicesFor(d) - 1, min: 0, max: 20, prefer: prefer);
  return ChoiceExercise(
    prompt: 'Écoute bien et touche le nombre $n.',
    skills: const ['math.nombres_20'],
    choices: _numberChoices(ctx, n, others),
    mode: ReadingMode.listening,
    stimulusSpeak: '$n',
    hint: n >= 10 ? 'Ce nombre a 2 chiffres.' : 'Ce nombre a un seul chiffre.',
    correction: 'Le nombre $n s’écrit $n.',
  );
}

/// m17 — Le plus grand / le plus petit nombre jusqu'à 20.
Exercise m17(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final k = ctx.choicesFor(d);
  final nums = <int>[];
  var guard = 0;
  final base = _between(ctx, 0, 20);
  while (nums.length < k && guard++ < 500) {
    final v = d == 3 ? _between(ctx, (base - 4).clamp(0, 20), (base + 4).clamp(0, 20)) : _between(ctx, 0, 20);
    final gap = d == 1 ? 5 : 1;
    if (nums.every((x) => (x - v).abs() >= gap)) nums.add(v);
  }
  if (nums.length < k) throw GenerationException('Comparaison impossible');
  final big = d == 1 || ctx.rng.nextBool();
  final answer = big ? nums.reduce((a, b) => a > b ? a : b) : nums.reduce((a, b) => a < b ? a : b);
  return ChoiceExercise(
    prompt: big ? 'Touche le plus grand nombre.' : 'Touche le plus petit nombre.',
    skills: const ['math.comparer_20'],
    choices: _numberChoices(ctx, answer, nums.where((x) => x != answer).toList()),
    hint: 'Regarde d’abord les dizaines, puis les unités.',
    correction: '$answer est le plus ${big ? 'grand' : 'petit'}.',
  );
}

/// m18 — Compléments à 10 (panier à remplir, puis calcul).
Exercise m18(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final a = _between(ctx, d == 1 ? 5 : 1, 9);
  final answer = 10 - a;
  if (d == 1) {
    return QuantityExercise(
      prompt: 'Il y a $a étoiles dans la boîte. Ajoute des étoiles pour en avoir 10.',
      skills: const ['math.complements_10'],
      target: 10,
      prop: 'star',
      tokens: const [1],
      maxObjects: 10,
      initial: a,
      stimulus: const Face(text: '10'),
      hint: 'Compte à partir de $a jusqu’à 10.',
      correction: '$a + $answer = 10.',
    );
  }
  final others = _distractors(ctx, answer, ctx.choicesFor(d) - 1, min: 0, max: 10, prefer: [answer + 1, answer - 1, a]);
  return ChoiceExercise(
    prompt: d == 2 ? 'Combien faut-il ajouter à $a pour faire 10 ?' : 'Complète : $a + ? = 10.',
    skills: const ['math.complements_10'],
    choices: _numberChoices(ctx, answer, others),
    stimulus: d == 2 ? Face(text: '$a + ? = 10', count: a, prop: 'star') : Face(text: '$a + ? = 10'),
    hint: 'Pense aux doigts de tes deux mains : $a, et combien pour faire 10 ?',
    correction: '$a + $answer = 10.',
  );
}

/// m19 — Additions jusqu'à 20 (10 + n, sans puis avec passage de la dizaine).
Exercise m19(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  late int a, b;
  switch (d) {
    case 1:
      a = 10;
      b = _between(ctx, 1, 9);
      if (ctx.rng.nextBool()) (a, b) = (b, a);
    case 2:
      a = _between(ctx, 11, 17);
      b = _between(ctx, 1, 19 - a);
      if (a % 10 + b >= 10) b = 9 - a % 10;
      if (b < 1) (a, b) = (11, _between(ctx, 1, 8));
    default:
      a = _between(ctx, 5, 9);
      b = _between(ctx, 10 - a + 1, 9).clamp(1, 20 - a);
  }
  final s = a + b;
  final others = _distractors(
    ctx,
    s,
    ctx.choicesFor(d) - 1,
    min: 0,
    max: 20,
    prefer: [s + 1, s - 1, if (s >= 10) s - 10, if (s + 10 <= 20) s + 10],
  );
  return ChoiceExercise(
    prompt: 'Combien font $a + $b ?',
    skills: const ['math.addition_20'],
    choices: _numberChoices(ctx, s, others),
    stimulus: Face(text: '$a + $b'),
    hint: d == 3 ? 'Fais d’abord 10 avec $a, puis ajoute le reste.' : 'Pars du plus grand nombre et avance.',
    correction: '$a + $b = $s.',
  );
}

/// m20 — Soustractions jusqu'à 20.
Exercise m20(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  late int a, b;
  switch (d) {
    case 1:
      a = _between(ctx, 11, 19);
      b = ctx.rng.nextBool() ? a - 10 : 10;
    case 2:
      a = _between(ctx, 12, 19);
      b = _between(ctx, 1, a % 10);
    default:
      a = _between(ctx, 11, 18);
      b = _between(ctx, a % 10 + 1, 9);
  }
  final r = a - b;
  final others = _distractors(
    ctx,
    r,
    ctx.choicesFor(d) - 1,
    min: 0,
    max: 20,
    prefer: [r + 1, r - 1, if (r + 10 <= 20) r + 10, if (r >= 10) r - 10, a + b <= 20 ? a + b : r + 2],
  );
  return ChoiceExercise(
    prompt: 'Combien font $a − $b ?',
    skills: const ['math.soustraction_20'],
    choices: _numberChoices(ctx, r, others),
    stimulus: Face(text: '$a − $b'),
    hint: d == 3 ? 'Descends d’abord jusqu’à 10, puis enlève le reste.' : 'Recule de $b à partir de $a.',
    correction: '$a − $b = $r.',
  );
}

/// m21 — Doubles et moitiés.
Exercise m21(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final half = d == 3 && ctx.rng.nextBool();
  final n = switch (d) {
    1 => _between(ctx, 1, 5),
    _ => _between(ctx, 2, 10),
  };
  final t = ctx.pickOne(_things);
  if (half) {
    final whole = n * 2;
    final others = _distractors(ctx, n, ctx.choicesFor(d) - 1, min: 0, max: 20, prefer: [n + 1, n - 1, whole, n + 2]);
    return ChoiceExercise(
      prompt: 'Quelle est la moitié de $whole ?',
      skills: const ['math.doubles'],
      choices: _numberChoices(ctx, n, others),
      stimulus: Face(text: '$whole'),
      hint: 'Partage $whole en 2 parts pareilles.',
      correction: 'La moitié de $whole, c’est $n, car $n + $n = $whole.',
    );
  }
  final ans = n * 2;
  final others = _distractors(
    ctx,
    ans,
    ctx.choicesFor(d) - 1,
    min: 0,
    max: 20,
    prefer: [ans + 1, ans - 1, n + 1, n, ans + 2],
  );
  return ChoiceExercise(
    prompt: 'Quel est le double de $n ?',
    skills: const ['math.doubles'],
    choices: _numberChoices(ctx, ans, others, face: _numFace(d, t.prop)),
    stimulus: d == 1 ? Face(count: n, prop: t.prop) : Face(text: '$n + $n'),
    hint: 'Le double, c’est 2 fois le même nombre : $n + $n.',
    correction: 'Le double de $n, c’est $ans.',
  );
}

/// m22 — Payer une somme avec des pièces (1, 2, 5 étoiles).
Exercise m22(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final (tokens, target) = switch (d) {
    1 => (const [1, 2], _between(ctx, 2, 6)),
    2 => (const [1, 2, 5], _between(ctx, 5, 10)),
    _ => (const [1, 2, 5], _between(ctx, 8, 20)),
  };
  return QuantityExercise(
    prompt: 'Paie $target étoiles au marchand avec tes pièces.',
    skills: const ['math.monnaie'],
    target: target,
    prop: 'coin1',
    tokens: tokens,
    maxObjects: 10,
    stimulus: Face(text: '$target'),
    hint: d == 1 ? 'Une pièce de 2 vaut 2 étoiles.' : 'Commence par les grosses pièces de 5.',
    correction: 'Il fallait $target étoiles en tout.',
  );
}

const _shopItems = [
  ('la pomme', 'apple'),
  ('la fleur', 'flower'),
  ('le bonbon', 'candy'),
  ('le coquillage', 'shell'),
  ('la plume', 'feather'),
  ('la cloche', 'bell'),
  ('la lanterne', 'lantern'),
  ('le livre', 'book'),
  ('la baguette', 'wand'),
  ('le cadeau', 'gift'),
];

String _stars(int n) => n == 1 ? 'une étoile' : '$n étoiles';

/// m23 — Le marché : calculer un prix ou une monnaie rendue.
Exercise m23(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final items = ctx.shuffled(_shopItems);
  late String prompt;
  late int answer;
  late List<int> prefer;
  if (d < 3) {
    final p1 = d == 1 ? _between(ctx, 1, 3) : _between(ctx, 2, 6);
    final p2 = d == 1 ? _between(ctx, 1, 3) : _between(ctx, 1, 10 - p1);
    answer = p1 + p2;
    prompt =
        '${_cap(items[0].$1)} coûte ${_stars(p1)} et ${items[1].$1} coûte ${_stars(p2)}. '
        'Combien faut-il payer pour les deux ?';
    prefer = [answer + 1, answer - 1, p1, p2];
  } else {
    final budget = _between(ctx, 10, 20);
    final price = _between(ctx, 3, budget - 1);
    final (name, _) = _twoNames(ctx);
    answer = budget - price;
    prompt =
        '$name a $budget étoiles. Elle achète ${items[0].$1} à ${_stars(price)}. '
        'Combien d’étoiles lui reste-t-il ?';
    prefer = [answer + 1, answer - 1, budget + price <= 20 ? budget + price : answer + 2, price];
  }
  final others = _distractors(ctx, answer, ctx.choicesFor(d) - 1, min: 0, max: 20, prefer: prefer);
  return ChoiceExercise(
    prompt: prompt,
    skills: const ['math.monnaie'],
    choices: _numberChoices(
      ctx,
      answer,
      others,
      face: (v) => Face(text: '$v', prop: 'coin1'),
    ),
    stimulus: Face(prop: items[0].$2),
    hint: d < 3 ? 'Ajoute les deux prix.' : 'Enlève le prix à ce que tu as.',
    correction: 'La réponse est ${_stars(answer)}.',
  );
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

// ============================================================ jusqu'à 100

/// m24 — Nombres jusqu'à 100 : reconnaître, dizaines et unités.
Exercise m24(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final n = _between(ctx, d == 1 ? 21 : 11, 99);
  final t = n ~/ 10, u = n % 10;
  final k = ctx.choicesFor(d);
  if (d == 2) {
    // « 34, c'est … » → choix « 3 dizaines et 4 unités ».
    final opts = <(int, int)>[];
    final cands = ctx.shuffled([if (u != 0 && u != t) (u, t), (t + 1, u), (t - 1, u), (t, u + 1), (t, u - 1)]);
    for (final c in cands) {
      if (opts.length >= k - 1) break;
      if (c.$1 >= 1 && c.$1 <= 9 && c.$2 >= 0 && c.$2 <= 9 && c != (t, u) && !opts.contains(c)) opts.add(c);
    }
    return ChoiceExercise(
      prompt: '$n, c’est combien de dizaines et d’unités ?',
      skills: const ['math.nombres_100'],
      choices: ctx.shuffled([
        Choice(Face(text: _du(t, u)), correct: true),
        for (final o in opts) Choice(Face(text: _du(o.$1, o.$2))),
      ]),
      stimulus: Face(text: '$n'),
      hint: 'Le chiffre de gauche dit les dizaines, celui de droite les unités.',
      correction: '$n, c’est ${_du(t, u)}.',
    );
  }
  final prefer = [?_swap(n), n + 1, n - 1, n + 10, n - 10, if (d == 3) t + u];
  final others = _distractors(ctx, n, k - 1, min: d == 1 ? 10 : 1, max: 100, prefer: prefer);
  if (d == 1) {
    return ChoiceExercise(
      prompt: 'Écoute bien et touche le nombre $n.',
      skills: const ['math.nombres_100'],
      choices: _numberChoices(ctx, n, others),
      mode: ReadingMode.listening,
      stimulusSpeak: '$n',
      hint: 'Écoute d’abord les dizaines.',
      correction: '$n s’écrit avec $t puis $u.',
    );
  }
  return ChoiceExercise(
    prompt: '${_cap(_du(t, u))} : quel nombre est-ce ?',
    skills: const ['math.nombres_100'],
    choices: _numberChoices(ctx, n, others),
    stimulus: Face(text: _du(t, u)),
    hint: 'Écris d’abord le chiffre des dizaines, puis celui des unités.',
    correction: '${_cap(_du(t, u))}, c’est $n.',
  );
}

/// m25 — Grand escalier : ranger des nombres jusqu'à 100.
Exercise m25(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final set = <int>{};
  if (d == 1) {
    // 3 nombres de dizaines différentes.
    for (final tens in ctx.shuffled(List.generate(9, (i) => i + 1)).take(3)) {
      set.add(tens * 10 + ctx.rng.nextInt(10));
    }
  } else if (d == 2) {
    var guard = 0;
    while (set.length < 4 && guard++ < 200) {
      set.add(_between(ctx, 0, 100));
    }
  } else {
    // 5 nombres avec pièges : chiffres inversés et même dizaine.
    final n = _between(ctx, 12, 98);
    set.add(n);
    final s = _swap(n);
    if (s != null) set.add(s);
    set.add(n ~/ 10 * 10 + (n % 10 + 3) % 10);
    var guard = 0;
    while (set.length < 5 && guard++ < 200) {
      set.add(_between(ctx, 0, 100));
    }
  }
  final nums = set.toList()..sort();
  return OrderExercise(
    prompt: 'Range les marches de l’escalier du plus petit au plus grand nombre.',
    skills: const ['math.comparer_100'],
    pieces: [for (final n in nums) Face(text: '$n', prop: 'stairStep')],
    joiner: ' ',
    hint: 'Compare d’abord les dizaines.',
    correction: 'Dans l’ordre : ${nums.join(', ')}.',
  );
}

/// m26 — Additions jusqu'à 100 (dizaines, sans puis avec retenue).
Exercise m26(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  late int a, b;
  switch (d) {
    case 1:
      final ta = _between(ctx, 1, 8);
      a = ta * 10;
      b = _between(ctx, 1, 9 - ta) * 10;
    case 2:
      final ta = _between(ctx, 1, 8), ua = _between(ctx, 0, 8);
      a = ta * 10 + ua;
      final ub = _between(ctx, 1, 9 - ua);
      final tb = _between(ctx, 0, 9 - ta - 1);
      b = tb * 10 + ub;
    default:
      final ua = _between(ctx, 2, 9), ub = _between(ctx, 10 - ua, 9);
      final ta = _between(ctx, 1, 7);
      final tb = _between(ctx, 0, 8 - ta);
      a = ta * 10 + ua;
      b = tb * 10 + ub;
  }
  final s = a + b;
  final others = _distractors(
    ctx,
    s,
    ctx.choicesFor(d) - 1,
    min: 0,
    max: 100,
    prefer: [s + 10, s - 10, s + 1, s - 1, ?_swap(s)],
  );
  return ChoiceExercise(
    prompt: 'Combien font $a + $b ?',
    skills: const ['math.addition_100'],
    choices: _numberChoices(
      ctx,
      s,
      others,
      face: (v) => Face(text: '$v', prop: 'bridgePlank'),
    ),
    stimulus: Face(text: '$a + $b'),
    hint: 'Ajoute les dizaines ensemble, puis les unités ensemble.',
    correction: '$a + $b = $s.',
  );
}

/// m27 — Soustractions jusqu'à 100.
Exercise m27(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  late int a, b;
  switch (d) {
    case 1:
      final ta = _between(ctx, 2, 9);
      a = ta * 10;
      b = _between(ctx, 1, ta - 1) * 10;
    case 2:
      final ta = _between(ctx, 2, 9), ua = _between(ctx, 1, 9);
      a = ta * 10 + ua;
      b = _between(ctx, 0, ta - 1) * 10 + _between(ctx, 1, ua);
    default:
      final ta = _between(ctx, 2, 9), ua = _between(ctx, 0, 8);
      a = ta * 10 + ua;
      b = _between(ctx, 0, ta - 2) * 10 + _between(ctx, ua + 1, 9);
  }
  final r = a - b;
  final others = _distractors(
    ctx,
    r,
    ctx.choicesFor(d) - 1,
    min: 0,
    max: 100,
    prefer: [r + 10, r - 10, r + 1, r - 1, ?_swap(r)],
  );
  return ChoiceExercise(
    prompt: 'Combien font $a − $b ?',
    skills: const ['math.soustraction_100'],
    choices: _numberChoices(ctx, r, others),
    stimulus: Face(text: '$a − $b'),
    hint: d == 3 ? 'Il faut casser une dizaine en 10 unités.' : 'Enlève d’abord les dizaines, puis les unités.',
    correction: '$a − $b = $r.',
  );
}

/// m28 — Problèmes jusqu'à 20 (ajout, retrait, « de plus », « de moins »).
Exercise m28(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final p = _problem(ctx, d == 1 ? 15 : 20, allowCompare: d == 3);
  final others = _distractors(
    ctx,
    p.answer,
    ctx.choicesFor(d) - 1,
    min: 0,
    max: 20,
    prefer: [p.answer + 1, p.answer - 1, p.start, p.answer + 10, p.answer - 10],
  );
  return ChoiceExercise(
    prompt: p.text,
    skills: const ['math.probleme_20'],
    choices: _numberChoices(ctx, p.answer, others),
    stimulus: d == 1 && p.start <= 10 ? Face(count: p.start, prop: p.thing.prop) : null,
    hint: 'Est-ce qu’il y en a plus ou moins à la fin ?',
    correction: 'La réponse est ${p.answer}.',
  );
}

/// m29 — Groupements : addition répétée puis multiplication (CE1).
Exercise m29(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final groups = switch (d) {
    1 => _between(ctx, 2, 4),
    2 => _between(ctx, 2, 5),
    _ => _between(ctx, 2, 9),
  };
  final size = switch (d) {
    1 => _between(ctx, 2, 5),
    2 => ctx.pickOne(const [2, 3, 4, 5, 10]),
    _ => ctx.pickOne(const [2, 3, 4, 5, 10]),
  };
  final t = ctx.pickOne(_things);
  final p = groups * size;
  final others = _distractors(
    ctx,
    p,
    ctx.choicesFor(d) - 1,
    min: 1,
    max: 100,
    prefer: [p + size, p - size, groups + size, p + 1, p - 1],
  );
  final stim = switch (d) {
    1 => List.filled(groups, '$size').join(' + '),
    2 => '$groups fois $size',
    _ => '$groups × $size',
  };
  return ChoiceExercise(
    prompt: d == 3
        ? 'Combien font $groups fois $size ?'
        : 'Il y a $groups paniers. Dans chaque panier, il y a ${_qty(size, t)}. Combien ${_deMany(t)} en tout ?',
    skills: const ['math.multiplication'],
    choices: _numberChoices(ctx, p, others),
    stimulus: d == 1 ? Face(text: stim, count: size, prop: t.prop) : Face(text: stim),
    hint: 'Compte de $size en $size, $groups fois.',
    correction: '$stim = $p.',
  );
}

/// m30 — Nombres jusqu'à 1000 : entendre, centaines-dizaines-unités.
Exercise m30(GenContext ctx, int difficulty) {
  final d = _d(difficulty);
  final k = ctx.choicesFor(d);
  late int n;
  final prefer = <int>[];
  if (d == 1) {
    n = _between(ctx, 1, 9) * 100 + (ctx.rng.nextBool() ? 0 : _between(ctx, 1, 9) * 10);
    prefer.addAll([n + 100, n - 100, n ~/ 10, if (n % 100 != 0) n ~/ 100 * 100 + (n % 100) ~/ 10]);
  } else {
    n = _between(ctx, 101, 999);
    final c = n ~/ 100, t = (n ~/ 10) % 10, u = n % 10;
    prefer.addAll([
      c * 100 + u * 10 + t,
      t * 100 + c * 10 + u,
      u * 100 + t * 10 + c,
      n + 100,
      n - 100,
      n + 10,
      n - 10,
      c * 10 + u, // « trois cent cinq » écrit 35
    ]);
  }
  final others = _distractors(ctx, n, k - 1, min: 1, max: 1000, prefer: prefer);
  if (d < 3) {
    return ChoiceExercise(
      prompt: 'Écoute bien et touche le nombre $n.',
      skills: const ['math.nombres_1000'],
      choices: _numberChoices(ctx, n, others),
      mode: ReadingMode.listening,
      stimulusSpeak: '$n',
      hint: 'Écoute d’abord les centaines.',
      correction: 'Le nombre était $n.',
    );
  }
  final c = n ~/ 100, t = (n ~/ 10) % 10, u = n % 10;
  final desc =
      '${_nFem(c, 'centaine', 'centaines')}, ${_nFem(t, 'dizaine', 'dizaines')} et ${_nFem(u, 'unité', 'unités')}';
  return ChoiceExercise(
    prompt: '${_cap(desc)} : quel nombre est-ce ?',
    skills: const ['math.nombres_1000'],
    choices: _numberChoices(ctx, n, others),
    stimulus: Face(text: desc),
    hint: 'Écris les centaines, puis les dizaines, puis les unités.',
    correction: '${_cap(desc)}, c’est $n.',
  );
}
