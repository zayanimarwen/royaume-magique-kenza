import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/adaptive_engine.dart';
import 'package:royaume_kenza/core/pedagogy/content_bank.dart';
import 'package:royaume_kenza/core/pedagogy/curriculum.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/core/pedagogy/generators/gen_context.dart';
import 'package:royaume_kenza/core/pedagogy/generators/math_generators.dart';
import 'package:royaume_kenza/core/pedagogy/learner_model.dart';

dynamic _json(String f) => jsonDecode(File('assets/content/$f').readAsStringSync());

const _mechanics = {
  'choice',
  'quantity',
  'order',
  'pairs',
  'sort',
  'shapes',
  'pattern',
  'bridge',
  'stairs',
  'merchant',
  'basket',
  'story_problem',
};
const _props = {
  'star',
  'heart',
  'flower',
  'crown',
  'apple',
  'basket',
  'coin1',
  'coin2',
  'coin5',
  'fish',
  'bubble',
  'wagon',
  'locomotive',
  'chestClosed',
  'chestOpen',
  'key',
  'dragon',
  'tree',
  'mushroom',
  'moon',
  'sun',
  'cloud',
  'butterfly',
  'shell',
  'snowflake',
  'candy',
  'wand',
  'mapPin',
  'lock',
  'gift',
  'bridgePlank',
  'stairStep',
  'magnifier',
  'book',
  'feather',
  'egg',
  'leaf',
  'castleSmall',
  'door',
  'bell',
  'lantern',
};
const _shapes = {
  'circle',
  'square',
  'triangle',
  'rectangle',
  'star',
  'heart',
  'hexagon',
  'oval',
  'diamond',
  'semicircle',
};
const _pictures = {'castle', 'rocket', 'house', 'tree', 'boat', 'flower', 'robot', 'unicorn'};

/// Nombre minimal de pièces pour payer [target] (null si impossible).
int? _minCoins(int target, List<int> tokens) {
  final best = List<int?>.filled(target + 1, null)..[0] = 0;
  for (var v = 1; v <= target; v++) {
    for (final t in tokens) {
      if (t <= v && best[v - t] != null) {
        final c = best[v - t]! + 1;
        if (best[v] == null || c < best[v]!) best[v] = c;
      }
    }
  }
  return best[target];
}

Iterable<int> _ints(String? s) =>
    s == null ? const [] : RegExp(r'\d+').allMatches(s).map((m) => int.parse(m.group(0)!));

Iterable<int> _faceInts(Face f) => [..._ints(f.text), if (f.count != null) f.count!];

int? _eval(String s) {
  final m = RegExp(r'^(\d+) ([+−]) (\d+)$').firstMatch(s.trim());
  if (m == null) return null;
  final a = int.parse(m.group(1)!), b = int.parse(m.group(3)!);
  return m.group(2) == '+' ? a + b : a - b;
}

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

  test('registry: 30 templates, unique ids, valid mechanics, all math skills covered', () {
    expect(mathTemplates.length, 30);
    expect(mathTemplates.map((t) => t.id).toSet().length, 30);
    for (final t in mathTemplates) {
      expect(curriculum.skills[t.skill]?.kind, SkillKind.math, reason: t.id);
      expect(t.mechanics, isNotEmpty);
      expect(_mechanics.containsAll(t.mechanics), isTrue, reason: '${t.id} ${t.mechanics}');
      expect(mathSkillMax.containsKey(t.skill), isTrue);
    }
    final mathSkills = curriculum.byKind(SkillKind.math).map((s) => s.id).toSet();
    expect(mathTemplates.map((t) => t.skill).toSet(), mathSkills);
  });

  for (final t in mathTemplates) {
    group('${t.id} ${t.skill}', () {
      for (var d = 1; d <= 3; d++) {
        test('difficulty $d: 200 valid exercises', () {
          final max = mathSkillMax[t.skill]!;
          final correctPositions = <int>{};
          for (var seed = 0; seed < 200; seed++) {
            final why = '${t.id} d$d seed $seed';
            final e = t.generate(ctxFor(seed * 31 + d), d);
            expect(e.prompt.trim(), isNotEmpty, reason: why);
            expect(e.skills, contains(t.skill), reason: why);
            final nums = <int>[..._ints(e.prompt), if (e.stimulus != null) ..._faceInts(e.stimulus!)];
            final texts = <String>[e.prompt, e.stimulus?.text ?? ''];
            switch (e) {
              case ChoiceExercise():
                expect(e.choices.length, greaterThanOrEqualTo(2), reason: why);
                expect(e.correctCount, 1, reason: why);
                expect(e.choices.map((c) => c.face.key).toSet().length, e.choices.length, reason: '$why duplicates');
                correctPositions.add(e.choices.indexWhere((c) => c.correct));
                for (final c in e.choices) {
                  nums.addAll(_faceInts(c.face));
                  texts.add(c.face.text ?? '');
                  if (c.face.prop != null) expect(_props, contains(c.face.prop), reason: why);
                  if (c.face.shape != null) expect(_shapes, contains(c.face.shape), reason: why);
                }
                // Calculs : la bonne réponse est juste, les autres fausses.
                final stim = e.stimulus?.text;
                final v = stim == null ? null : _eval(stim);
                if (v != null && !e.choices.first.face.text!.contains(' ')) {
                  for (final c in e.choices) {
                    expect(int.parse(c.face.text!) == v, c.correct, reason: '$why $stim');
                  }
                }
                if (t.mechanics.contains('bridge') &&
                    e.choices.first.face.prop == 'bridgePlank' &&
                    stim != null &&
                    _eval(e.choices.first.face.text!) != null) {
                  final target = int.parse(stim);
                  for (final c in e.choices) {
                    expect(_eval(c.face.text!) == target, c.correct, reason: '$why ${c.face.text}');
                  }
                }
                if (t.mechanics.contains('pattern')) _checkPattern(e, why);
              case QuantityExercise():
                expect(e.target, greaterThanOrEqualTo(0), reason: why);
                expect(e.initial, greaterThanOrEqualTo(0), reason: why);
                expect(e.initial, lessThanOrEqualTo(e.maxObjects), reason: why);
                expect(e.target, isNot(e.initial), reason: why);
                expect(_props, contains(e.prop), reason: why);
                expect(e.tokens, isNotEmpty);
                if (e.tokens.length == 1 && e.tokens.first == 1) {
                  expect(e.target, lessThanOrEqualTo(e.maxObjects), reason: why);
                } else {
                  final m = _minCoins(e.target, e.tokens);
                  expect(m, isNotNull, reason: why);
                  expect(m!, lessThanOrEqualTo(e.maxObjects), reason: why);
                }
                nums.addAll([e.target, e.initial]);
              case OrderExercise():
                expect(e.pieces, isNotEmpty, reason: why);
                final values = [for (final p in e.pieces) int.parse(p.text!)];
                nums.addAll(values);
                for (var i = 1; i < values.length; i++) {
                  expect(values[i], greaterThan(values[i - 1]), reason: '$why stairs');
                }
                expect(values.length, greaterThanOrEqualTo(3));
              case ShapePuzzleExercise():
                expect(e.shapes.length, greaterThanOrEqualTo(3), reason: why);
                expect(_shapes.containsAll(e.shapes), isTrue, reason: why);
                expect(_pictures, contains(e.picture), reason: why);
              default:
                fail('$why: type inattendu ${e.runtimeType}');
            }
            for (final n in nums) {
              expect(n, inInclusiveRange(0, max), reason: '$why: $n hors plage');
            }
            for (final s in texts) {
              // Un signe moins non précédé d'un nombre (ou de ?) serait un nombre négatif.
              expect(RegExp(r'(^|[^\d?\s])\s*[-−]\s?\d').hasMatch(s), isFalse, reason: '$why négatif : $s');
            }
          }
          // La bonne réponse ne doit pas être toujours au même endroit.
          if (correctPositions.isNotEmpty) expect(correctPositions.length, greaterThan(1), reason: t.id);
        });
      }
    });
  }

  test('difficulty changes the exercises (ranges or number of choices)', () {
    for (final t in mathTemplates) {
      String sig(int d) => [
        for (var s = 0; s < 30; s++)
          switch (t.generate(ctxFor(s), d)) {
            ChoiceExercise(:final choices, :final prompt, :final stimulus) =>
              '${choices.length}|$prompt|${stimulus?.key}',
            final e =>
              '${e.prompt}|${e.stimulus?.key}|${e is OrderExercise ? e.pieces.length : ''}'
                  '${e is ShapePuzzleExercise ? e.shapes.length : ''}${e is QuantityExercise ? e.tokens : ''}',
          },
      ].join('/');
      expect(sig(1) == sig(3), isFalse, reason: t.id);
    }
  });
}

/// Vérifie le format des suites logiques et l'absence d'ambiguïté.
void _checkPattern(ChoiceExercise e, String why) {
  final tokens = e.stimulus!.text!.split(' ');
  expect(tokens.where((t) => t == '?').length, 1, reason: why);
  for (final t in tokens) {
    if (t == '?') continue;
    final parts = t.split(':');
    if (parts[0] == 'prop') {
      expect(parts.length, 2, reason: why);
      expect(_props, contains(parts[1]), reason: why);
    } else {
      expect(parts[0], 'shape', reason: why);
      expect(parts.length, 3, reason: why);
      expect(_shapes, contains(parts[1]), reason: why);
    }
  }
  final gap = tokens.indexOf('?');
  String? expected;
  for (var p = 1; p <= tokens.length ~/ 2; p++) {
    var ok = true;
    String? at;
    for (var i = 0; i < tokens.length && ok; i++) {
      if (i == gap) continue;
      for (var j = i % p; j < tokens.length; j += p) {
        if (j != gap && tokens[j] != tokens[i]) ok = false;
      }
      if (i % p == gap % p) at = tokens[i];
    }
    if (ok && at != null) {
      expected = at;
      break;
    }
  }
  expect(expected, isNotNull, reason: '$why ${e.stimulus!.text}');
  String tokenOf(Face f) => f.prop != null ? 'prop:${f.prop}' : 'shape:${f.shape}:${f.color}';
  final correct = e.choices.firstWhere((c) => c.correct);
  expect(tokenOf(correct.face), expected, reason: '$why ${e.stimulus!.text}');
}
