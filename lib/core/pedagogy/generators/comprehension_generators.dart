/// Générateurs de compréhension : histoires écoutées ou lues, questions,
/// chronologie, consignes en plusieurs étapes, personnages.
///
/// Dart pur. Les réponses des histoires « à écouter » sont prononcées quand on
/// les touche ; celles des histoires « à lire » restent muettes (lecture
/// autonome).
library;

import '../content.dart';
import '../exercise.dart';
import 'gen_context.dart';
import 'reading_generators.dart' show GenerationException;

/// Objets utilisables dans les consignes (clés partagées avec stories.json).
const instructionObjects = <String, String>{
  'etoile': 'l’étoile',
  'fleur': 'la fleur',
  'couronne': 'la couronne',
  'coeur': 'le cœur',
  'lune': 'la lune',
  'soleil': 'le soleil',
  'pomme': 'la pomme',
  'cle': 'la clé',
  'coffre': 'le coffre',
  'baguette': 'la baguette',
  'papillon': 'le papillon',
  'champignon': 'le champignon',
  'nuage': 'le nuage',
  'coquillage': 'le coquillage',
  'flocon': 'le flocon',
  'bonbon': 'le bonbon',
};

List<Story> _playableStories(GenContext ctx) => [
  for (final s in ctx.bank.stories)
    if (ctx.bank.isPlayable(s.id)) s,
];

Story _story(GenContext ctx, String storyId) {
  final s = ctx.bank.story(storyId);
  if (s == null) throw GenerationException('Histoire inconnue : $storyId');
  return s;
}

/// Histoire racontée par Luna (niveau ≤ difficulté + 1).
Exercise storyListen(GenContext ctx, int difficulty) {
  final all = _playableStories(ctx).where((s) => s.listenMode).toList();
  var pool = all.where((s) => s.level <= difficulty + 1).toList();
  if (pool.isEmpty) pool = all;
  if (pool.isEmpty) throw GenerationException('Aucune histoire à écouter');
  final s = ctx.pickFresh(pool, 1, (x) => x.id).first;
  return StoryExercise(
    prompt: 'Installe-toi bien et écoute l’histoire « ${s.title} ».',
    skills: const ['comp.orale', 'comp.personnages'],
    storyId: s.id,
    narrated: true,
    itemId: s.id,
    mode: ReadingMode.listening,
  );
}

final _wordRe = RegExp(r"[a-zA-ZàâäéèêëîïôöùûüçœÀÂÉÈÊËÎÏÔÙÛÇŒ]+");

/// Part des mots de l'histoire déchiffrables avec les correspondances connues.
double decodableRatio(GenContext ctx, Story s) {
  var total = 0, ok = 0;
  for (final p in s.pages) {
    for (final m in _wordRe.allMatches(p.text)) {
      total++;
      final w = ctx.bank.lookup(m.group(0)!);
      if (w != null && ctx.engine.decodable(w, ctx.known)) ok++;
    }
  }
  return total == 0 ? 0 : ok / total;
}

/// Histoire à lire seule (niveau ≤ difficulté + 1), la plus déchiffrable possible.
Exercise storyRead(GenContext ctx, int difficulty) {
  final all = _playableStories(ctx).where((s) => !s.listenMode).toList();
  var pool = all.where((s) => s.level <= difficulty + 1).toList();
  if (pool.isEmpty) pool = all;
  if (pool.isEmpty) throw GenerationException('Aucune histoire à lire');
  final ratios = {for (final s in pool) s.id: decodableRatio(ctx, s)};
  // Histoires entièrement (ou presque) déchiffrables, sinon les meilleures.
  var best = pool.where((s) => ratios[s.id]! >= 0.9).toList();
  if (best.isEmpty) {
    final top = ratios.values.reduce((a, b) => a > b ? a : b);
    best = pool.where((s) => ratios[s.id]! >= top - 0.1).toList();
  }
  final s = ctx.pickFresh(best, 1, (x) => x.id).first;
  return StoryExercise(
    prompt: 'Lis l’histoire « ${s.title} ». Tourne la page quand tu as fini.',
    skills: const ['comp.histoire_lue', 'comp.phrase'],
    storyId: s.id,
    narrated: false,
    itemId: s.id,
    mode: ReadingMode.autonomous,
  );
}

String _questionSkill(StoryQuestion q, bool listen) => switch (q.type) {
  'personnage' || 'action' => 'comp.personnages',
  _ => listen ? 'comp.orale' : 'comp.histoire_lue',
};

ChoiceExercise _questionExercise(GenContext ctx, Story s, StoryQuestion q, {String? prefix}) {
  final listen = s.listenMode;
  final seen = <String>{};
  final choices = <Choice>[];
  for (var i = 0; i < q.choices.length; i++) {
    final c = q.choices[i];
    if (!seen.add(c.toLowerCase()) && i != q.answer) continue;
    choices.add(
      Choice(
        Face(text: c, speak: listen ? c : null),
        correct: i == q.answer,
        itemId: s.id,
      ),
    );
  }
  final answer = q.choices[q.answer];
  return ChoiceExercise(
    prompt: prefix == null ? q.prompt : '$prefix ${q.prompt}',
    skills: [_questionSkill(q, listen)],
    itemId: s.id,
    choices: ctx.shuffled(choices),
    mode: listen ? ReadingMode.listening : ReadingMode.autonomous,
    hint: q.type == 'inference'
        ? 'Repense à ce que ressentent les personnages.'
        : 'Repense à l’histoire « ${s.title} ».',
    correction: 'La bonne réponse était : $answer.',
  );
}

/// Questions d'une histoire. Difficulté 1 : sans les questions d'inférence
/// (sauf s'il n'y a qu'elles) ; difficulté 2 : au plus 4 ; 3 : toutes.
List<ChoiceExercise> storyQuestions(GenContext ctx, String storyId, int difficulty) {
  final s = _story(ctx, storyId);
  final valid = s.questions
      .where((q) => q.answer >= 0 && q.answer < q.choices.length && q.choices.length >= 2)
      .toList();
  var qs = valid;
  if (difficulty <= 1) {
    final literal = valid.where((q) => q.type != 'inference').toList();
    if (literal.isNotEmpty) qs = literal;
  }
  if (difficulty == 2 && qs.length > 4) {
    // Garder l'ordre de l'histoire, en retirant des questions au hasard.
    final keep = ctx.shuffled(List.generate(qs.length, (i) => i)).take(4).toSet();
    qs = [
      for (var i = 0; i < qs.length; i++)
        if (keep.contains(i)) qs[i],
    ];
  }
  if (qs.isEmpty) throw GenerationException('Pas de question pour $storyId');
  return [for (final q in qs) _questionExercise(ctx, s, q)];
}

/// Remettre les événements d'une histoire dans l'ordre.
Exercise chronology(GenContext ctx, [String? storyId]) {
  final Story s;
  if (storyId != null) {
    s = _story(ctx, storyId);
  } else {
    final pool = _playableStories(ctx).where((x) => x.events.length >= 3).toList();
    if (pool.isEmpty) throw GenerationException('Aucune histoire à remettre en ordre');
    s = ctx.pickFresh(pool, 1, (x) => 'chrono:${x.id}').first;
  }
  if (s.events.length < 2) throw GenerationException('Pas assez d’événements dans ${s.id}');
  return OrderExercise(
    prompt: 'Remets l’histoire « ${s.title} » dans l’ordre : que se passe-t-il d’abord ?',
    skills: const ['comp.chronologie'],
    itemId: s.id,
    pieces: [for (final e in s.events) Face(text: e, speak: e)],
    joiner: ' ',
    mode: s.listenMode ? ReadingMode.listening : ReadingMode.guided,
    hint: 'Touche une image pour l’écouter. Cherche le début de l’histoire.',
    correction: 'D’abord : ${s.events.first}',
  );
}

int _stepsFor(int difficulty) => switch (difficulty) {
  <= 1 => 2,
  2 => 3,
  _ => 4,
};

String _instructionPrompt(List<String> steps) {
  final names = [for (final k in steps) instructionObjects[k] ?? k];
  return switch (names.length) {
    1 => 'Touche ${names[0]}.',
    2 => 'Touche d’abord ${names[0]}, puis ${names[1]}.',
    3 => 'Touche d’abord ${names[0]}, puis ${names[1]}, et enfin ${names[2]}.',
    _ =>
      'Touche d’abord ${names[0]}, puis ${names[1]}, ensuite ${names[2]}, et enfin ${names.sublist(3).join(', puis ')}.',
  };
}

/// Consignes successives : toucher des objets dans l'ordre.
/// 2 étapes (difficulté 1), 3 (2), 4 (3) ; 6 à 8 objets affichés.
Exercise instructions(GenContext ctx, int difficulty) {
  final n = _stepsFor(difficulty);
  final shown = (n + 4).clamp(6, 8);
  final fromStories = <StoryInstruction>[
    for (final s in _playableStories(ctx))
      for (final i in s.instructions)
        if (i.steps.length == n && i.steps.toSet().length == n && i.steps.every(instructionObjects.containsKey)) i,
  ];
  late final List<String> steps;
  late final String prompt;
  if (fromStories.isNotEmpty && ctx.rng.nextBool()) {
    final i = ctx.pickOne(fromStories);
    steps = i.steps;
    prompt = i.prompt;
  } else {
    steps = ctx.shuffled(instructionObjects.keys).take(n).toList();
    prompt = _instructionPrompt(steps);
  }
  final distractors = ctx.shuffled(instructionObjects.keys.where((k) => !steps.contains(k))).take(shown - n);
  return InstructionExercise(
    prompt: prompt,
    skills: const ['comp.consignes'],
    steps: steps,
    objects: ctx.shuffled([...steps, ...distractors]),
    hint: 'Écoute encore. D’abord : ${instructionObjects[steps.first] ?? steps.first}.',
  );
}

/// « Qui a … ? » : identifier un personnage d'une histoire.
Exercise characters(GenContext ctx) {
  final cands = <(Story, StoryQuestion)>[
    for (final s in _playableStories(ctx))
      for (final q in s.questions)
        if (q.type == 'personnage' && q.answer >= 0 && q.answer < q.choices.length) (s, q),
  ];
  if (cands.isEmpty) throw GenerationException('Aucune question de personnage');
  final picked = ctx.pickFresh(cands, 1, (c) => 'perso:${c.$1.id}:${c.$2.prompt}').first;
  return _questionExercise(ctx, picked.$1, picked.$2, prefix: 'Dans l’histoire « ${picked.$1.title} » :');
}
