import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/adaptive_engine.dart';
import 'package:royaume_kenza/core/pedagogy/content_bank.dart';
import 'package:royaume_kenza/core/pedagogy/curriculum.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/core/pedagogy/generators/comprehension_generators.dart';
import 'package:royaume_kenza/core/pedagogy/generators/gen_context.dart';
import 'package:royaume_kenza/core/pedagogy/learner_model.dart';

dynamic _json(String f) => jsonDecode(File('assets/content/$f').readAsStringSync());

void _checkChoices(ChoiceExercise e, String why, {required bool spoken}) {
  expect(e.prompt.trim(), isNotEmpty, reason: why);
  expect(e.choices.length, greaterThanOrEqualTo(2), reason: why);
  expect(e.correctCount, 1, reason: why);
  expect(e.choices.map((c) => c.face.key).toSet().length, e.choices.length, reason: why);
  for (final c in e.choices) {
    expect(c.face.text, isNotEmpty, reason: why);
    expect(c.face.speak != null, spoken, reason: why);
  }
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

  test('every story yields questions and a 4-event chronology', () {
    expect(bank.stories, isNotEmpty);
    for (final s in bank.stories) {
      for (var d = 1; d <= 3; d++) {
        final qs = storyQuestions(ctxFor(d), s.id, d);
        expect(qs, isNotEmpty, reason: s.id);
        if (d == 3) expect(qs.length, s.questions.length, reason: s.id);
        for (final q in qs) {
          _checkChoices(q, '${s.id} d$d', spoken: s.listenMode);
          expect(q.skills.length, 1);
          expect(
              q.skills.single,
              isIn(s.listenMode
                  ? ['comp.orale', 'comp.personnages']
                  : ['comp.histoire_lue', 'comp.personnages']),
              reason: s.id);
          expect(q.mode, s.listenMode ? ReadingMode.listening : ReadingMode.autonomous);
        }
      }
      final c = chronology(ctxFor(1), s.id) as OrderExercise;
      expect(c.pieces.length, 4, reason: s.id);
      expect(c.skills, ['comp.chronologie']);
      expect(c.pieces.map((p) => p.text).toList(), s.events);
      for (final p in c.pieces) {
        expect(p.speak, p.text);
      }
    }
  });

  test('question skills follow the question type', () {
    for (final s in bank.stories) {
      final qs = storyQuestions(ctxFor(0), s.id, 3);
      for (var i = 0; i < qs.length; i++) {
        final type = s.questions[i].type;
        final expected = (type == 'personnage' || type == 'action')
            ? 'comp.personnages'
            : (s.listenMode ? 'comp.orale' : 'comp.histoire_lue');
        expect(qs[i].skills.single, expected, reason: '${s.id} $type');
        final correct = qs[i].choices.firstWhere((c) => c.correct).face.text;
        expect(correct, s.questions[i].choices[s.questions[i].answer]);
      }
    }
  });

  test('chronology without story id', () {
    for (var seed = 0; seed < 50; seed++) {
      final c = chronology(ctxFor(seed)) as OrderExercise;
      expect(c.pieces.length, greaterThanOrEqualTo(3));
      expect(c.prompt, isNotEmpty);
    }
  });

  test('storyListen / storyRead respect mode and level', () {
    for (var d = 1; d <= 3; d++) {
      for (var seed = 0; seed < 50; seed++) {
        final l = storyListen(ctxFor(seed), d) as StoryExercise;
        final ls = bank.story(l.storyId)!;
        expect(ls.listenMode, isTrue);
        expect(ls.level, lessThanOrEqualTo(d + 1));
        expect(l.narrated, isTrue);
        expect(l.skills, ['comp.orale', 'comp.personnages']);
        final r = storyRead(ctxFor(seed), d) as StoryExercise;
        final rs = bank.story(r.storyId)!;
        expect(rs.listenMode, isFalse);
        expect(rs.level, lessThanOrEqualTo(d + 1));
        expect(r.narrated, isFalse);
        expect(r.mode, ReadingMode.autonomous);
      }
    }
  });

  test('storyRead prefers the most decodable stories', () {
    final ctx = ctxFor(0);
    final reads = bank.stories.where((s) => !s.listenMode && s.level <= 2).toList();
    final best = reads.map((s) => decodableRatio(ctx, s)).reduce(max);
    for (var seed = 0; seed < 30; seed++) {
      final r = storyRead(ctxFor(seed), 1) as StoryExercise;
      final ratio = decodableRatio(ctx, bank.story(r.storyId)!);
      expect(ratio >= 0.9 || ratio >= best - 0.1, isTrue);
    }
  });

  test('instructions: 2/3/4 steps, 6–8 distinct objects, steps shown', () {
    for (var d = 1; d <= 3; d++) {
      for (var seed = 0; seed < 200; seed++) {
        final e = instructions(ctxFor(seed), d) as InstructionExercise;
        final why = 'd$d seed $seed';
        expect(e.steps.length, d + 1, reason: why);
        expect(e.steps.toSet().length, e.steps.length, reason: why);
        expect(e.objects.length, inInclusiveRange(6, 8), reason: why);
        expect(e.objects.toSet().length, e.objects.length, reason: why);
        expect(e.objects.toSet().containsAll(e.steps), isTrue, reason: why);
        expect(instructionObjects.keys.toSet().containsAll(e.objects), isTrue, reason: why);
        expect(e.skills, ['comp.consignes']);
        expect(e.prompt, isNotEmpty);
      }
    }
  });

  test('characters: « Qui … ? » with one right answer', () {
    for (var seed = 0; seed < 100; seed++) {
      final e = characters(ctxFor(seed)) as ChoiceExercise;
      expect(e.prompt, contains('Qui'));
      expect(e.skills, ['comp.personnages']);
      final s = bank.story(e.itemId!)!;
      _checkChoices(e, 'seed $seed', spoken: s.listenMode);
    }
  });
}
