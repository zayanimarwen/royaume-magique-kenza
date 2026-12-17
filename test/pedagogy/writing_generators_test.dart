import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/adaptive_engine.dart';
import 'package:royaume_kenza/core/pedagogy/content_bank.dart';
import 'package:royaume_kenza/core/pedagogy/curriculum.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/core/pedagogy/generators/gen_context.dart';
import 'package:royaume_kenza/core/pedagogy/generators/writing_generators.dart';
import 'package:royaume_kenza/core/pedagogy/learner_model.dart';

dynamic _json(String f) => jsonDecode(File('assets/content/$f').readAsStringSync());

void main() {
  final curriculum = Curriculum.fromJson(_json('curriculum.json') as Map<String, dynamic>);
  final bank = ContentBank(
    curriculum: curriculum,
    wordsJson: [...(_json('words.json') as List), ...(_json('words_sentences.json') as List)],
    pseudoJson: _json('pseudowords.json') as List,
    sentencesJson: _json('sentences.json') as List,
    storiesJson: _json('stories.json') as List,
    dialoguesJson: _json('dialogues.json') as Map<String, dynamic>,
  );
  final engine = AdaptiveEngine(
    curriculum: curriculum,
    bank: bank,
    model: LearnerModel(),
    config: EngineConfig(readingOrder: curriculum.defaultReadingOrder),
  )..updateIntroductions();
  GenContext ctxFor(int seed) => GenContext(bank: bank, engine: engine, rng: Random(seed));

  const styles = {
    'write.trace_capitales': 'capitale',
    'write.trace_script': 'script',
    'write.trace_cursive': 'cursive',
  };

  test('traceLetter: style, single known letter, no immediate repeat', () {
    // Lettres simples des correspondances introduites.
    final known = <String>{};
    final ctx0 = ctxFor(0);
    for (final id in ctx0.known) {
      final g = ctx0.graphemeOf(id);
      if (id.startsWith('gpc.') && RegExp(r'^[a-z]$').hasMatch(g)) known.add(g);
    }
    expect(known, isNotEmpty);
    for (final entry in styles.entries) {
      for (var d = 1; d <= 3; d++) {
        for (var seed = 0; seed < 100; seed++) {
          final e = traceLetter(ctxFor(seed), entry.key, d) as TraceExercise;
          final why = '${entry.key} d$d seed $seed';
          expect(e.style, entry.value, reason: why);
          expect(e.letter.length, 1, reason: why);
          expect(RegExp(entry.value == 'capitale' ? r'^[A-Z]$' : r'^[a-z]$').hasMatch(e.letter), isTrue, reason: why);
          expect(known, contains(e.letter.toLowerCase()), reason: why);
          expect(e.skills.first, entry.key);
          expect(e.prompt, contains('Trace la lettre'));
          expect(e.prompt, contains('baguette magique'));
          expect(e.hint, isNotEmpty);
        }
      }
      // Avec un même contexte, les lettres récentes ne reviennent pas tant qu'il en reste.
      final ctx = ctxFor(42);
      final seen = <String>[];
      for (var i = 0; i < known.length; i++) {
        seen.add((traceLetter(ctx, entry.key, 2) as TraceExercise).letter.toLowerCase());
      }
      expect(seen.toSet().length, known.length);
    }
  });

  test('copyWord: mobile letters with model', () {
    for (var d = 1; d <= 3; d++) {
      for (var seed = 0; seed < 200; seed++) {
        final e = copyWord(ctxFor(seed), d) as OrderExercise;
        final why = 'd$d seed $seed';
        final word = e.stimulus!.text!;
        expect(e.showModel, isTrue, reason: why);
        expect(e.skills, ['write.encode_mot']);
        expect(e.pieces, isNotEmpty, reason: why);
        expect(e.pieces.map((p) => p.text).join(), word, reason: why);
        expect(e.pieces.every((p) => p.text!.length == 1), isTrue, reason: why);
        expect(
          word.length,
          lessThanOrEqualTo(switch (d) {
            1 => 4,
            2 => 6,
            _ => 8,
          }),
          reason: why,
        );
        expect(e.distractors.length, d, reason: why);
        for (final x in e.distractors) {
          expect(word.contains(x.text!), isFalse, reason: why);
        }
        expect(e.distractors.map((x) => x.text).toSet().length, e.distractors.length);
        expect(e.prompt, isNotEmpty);
      }
    }
  });
}
