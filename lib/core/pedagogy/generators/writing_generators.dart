/// Générateurs d'écriture : tracé de lettres et copie de mots.
///
/// Dart pur. Les lettres tracées sont prises en priorité parmi les
/// correspondances déjà introduites dont le graphème est une seule lettre.
library;

import '../content.dart';
import '../exercise.dart';
import 'gen_context.dart';
import 'reading_generators.dart' show GenerationException;

const _alphabet = 'abcdefghijklmnopqrstuvwxyz';
const _vowels = 'aeiouy';

/// Style de tracé associé à une compétence d'écriture.
String traceStyleFor(String skillId) => switch (skillId) {
  'write.trace_capitales' => 'capitale',
  'write.trace_cursive' => 'cursive',
  _ => 'script',
};

/// Lettres simples (a–z) des correspondances introduites, avec leur compétence.
Map<String, String> _knownLetters(GenContext ctx) {
  final out = <String, String>{};
  for (final id in ctx.known) {
    final s = ctx.curriculum.skills[id];
    if (s == null || !s.isReading || !id.startsWith('gpc.')) continue;
    final g = ctx.graphemeOf(id);
    if (g.length == 1 && _alphabet.contains(g)) out.putIfAbsent(g, () => id);
  }
  return out;
}

/// Tracer une lettre avec la baguette magique.
Exercise traceLetter(GenContext ctx, String skillId, int difficulty) {
  final style = traceStyleFor(skillId);
  final known = _knownLetters(ctx);
  // Difficulté 3 : tout l'alphabet est permis si les lettres connues sont peu nombreuses.
  final pool = known.length >= 3 || difficulty < 3
      ? (known.isNotEmpty ? known.keys.toList() : 'aiou'.split(''))
      : _alphabet.split('');
  final letter = ctx.pickFresh(pool, 1, (l) => 'trace:$style:$l').first;
  final shown = style == 'capitale' ? letter.toUpperCase() : letter;
  final skill = known[letter];
  final example = skill == null ? null : ctx.curriculum.skill(skill).examples.firstOrNull;
  final styleWord = switch (style) {
    'capitale' => 'capitale',
    'cursive' => 'en attaché',
    _ => 'minuscule',
  };
  final sound = _vowels.contains(letter) || skill == null
      ? 'Elle chante « $letter »'
      : 'Elle fait ${ctx.soundPhrase(skill)}';
  return TraceExercise(
    prompt: 'Trace la lettre $shown $styleWord avec ta baguette magique.',
    skills: [skillId, ?skill],
    letter: shown,
    style: style,
    hint: skill == null
        ? 'Suis les flèches et commence au point vert.'
        : '$sound${example == null ? '' : ', comme dans « $example »'}. Suis les flèches.',
  );
}

const _confusableLetters = {
  'b': ['d', 'p'],
  'd': ['b', 'q'],
  'p': ['q', 'b'],
  'q': ['p', 'd'],
  'm': ['n'],
  'n': ['m', 'u'],
  'u': ['n', 'v'],
  'v': ['u', 'w'],
  'i': ['l', 'j'],
  'l': ['i', 't'],
  'f': ['t'],
  't': ['f', 'l'],
  'a': ['o', 'e'],
  'o': ['a', 'e'],
  'e': ['a', 'c'],
  'c': ['e', 'o'],
  's': ['z'],
  'z': ['s'],
};

/// Copier un mot avec les lettres mobiles (modèle visible).
Exercise copyWord(GenContext ctx, int difficulty) {
  final maxLen = switch (difficulty) {
    <= 1 => 4,
    2 => 6,
    _ => 8,
  };
  bool fits(ReadingItem w) =>
      w.text.length >= 2 && w.text.length <= maxLen && RegExp(r'^[a-zàâäéèêëîïôöùûüçœ]+$').hasMatch(w.text);
  var pool = ctx.decodableWords().where(fits).toList();
  if (pool.isEmpty) pool = ctx.anyWords().where(fits).toList();
  if (pool.isEmpty) throw GenerationException('Aucun mot à copier');
  final w = ctx.pickFresh(pool, 1, (x) => 'copy:${x.id}').first;
  final letters = w.text.split('');
  final nDis = switch (difficulty) {
    <= 1 => 1,
    2 => 2,
    _ => 3,
  };
  final dis = <String>[];
  for (final l in letters) {
    for (final c in _confusableLetters[l] ?? const <String>[]) {
      if (!letters.contains(c) && !dis.contains(c)) dis.add(c);
    }
  }
  dis.shuffle(ctx.rng);
  final extra = ctx.shuffled(_alphabet.split('').where((c) => !letters.contains(c) && !dis.contains(c)));
  final chosen = [...dis, ...extra].take(nDis).toList();
  return OrderExercise(
    prompt: 'Copie le mot « ${w.text} » avec les lettres magiques.',
    skills: const ['write.encode_mot'],
    itemId: w.id,
    pieces: [for (final l in letters) Face(text: l)],
    distractors: [for (final c in chosen) Face(text: c)],
    showModel: true,
    mode: ReadingMode.guided,
    stimulus: Face(text: w.text),
    stimulusSpeak: w.text,
    hint: 'Regarde le modèle : la première lettre est « ${letters.first} ».',
    correction: '« ${w.text} » s’écrit ${letters.join(' ')}.',
  );
}
