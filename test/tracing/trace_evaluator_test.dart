import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/features/tracing/letter_strokes.dart';
import 'package:royaume_kenza/features/tracing/trace_evaluator.dart';

void main() {
  final all = <String, Stroke>{
    for (final style in LetterStyle.values)
      for (final l in tracingAlphabet.split(''))
        for (final (i, s) in strokesFor(l, style).indexed)
          '${style.name} $l #${i + 1}': s,
  };

  test('tolerances per difficulty', () {
    expect(TraceDifficulty.easy.tolerance, 0.12);
    expect(TraceDifficulty.normal.tolerance, 0.09);
    expect(TraceDifficulty.precise.tolerance, 0.06);
    expect(TraceDifficulty.precise.easier, TraceDifficulty.normal);
    expect(TraceDifficulty.easy.easier, TraceDifficulty.easy);
  });

  test('tracing exactly the target is accepted (every stroke, every level)',
      () {
    for (final d in TraceDifficulty.values) {
      for (final MapEntry(:key, :value) in all.entries) {
        final r = evaluateTrace(value.points, value, difficulty: d);
        expect(r.accepted, isTrue, reason: '$key $d $r');
        expect(r.coverage, 1.0);
        expect(r.accuracy, closeTo(1.0, 0.01));
      }
    }
  });

  test('a tap is enough for a dot', () {
    final dot = strokesFor('i', LetterStyle.script).last;
    expect(dot.isDot, isTrue);
    expect(evaluateTrace([dot.start], dot).accepted, isTrue);
  });

  test('tracing reversed is rejected with follow_direction', () {
    var checked = 0;
    for (final MapEntry(:key, :value) in all.entries) {
      if (value.length < 0.3) continue;
      final r = evaluateTrace(value.points.reversed.toList(), value);
      expect(r.accepted, isFalse, reason: key);
      expect(r.feedbackKey, TraceFeedback.followDirection, reason: '$key $r');
      expect(r.directionOk, isFalse);
      checked++;
    }
    expect(checked, greaterThan(60));
  });

  test('closed round "o" traced clockwise is rejected', () {
    final o = strokesFor('o', LetterStyle.script).single;
    final r = evaluateTrace(o.points.reversed.toList(), o);
    expect(r.feedbackKey, TraceFeedback.followDirection);
  });

  test('random scribbles are rejected', () {
    final rnd = math.Random(42);
    for (final MapEntry(:key, :value) in all.entries) {
      if (value.isDot) continue;
      final scribble = [
        for (var i = 0; i < 40; i++) P(rnd.nextDouble(), rnd.nextDouble()),
      ];
      final r = evaluateTrace(scribble, value);
      expect(r.accepted, isFalse, reason: '$key $r');
      expect(r.feedbackKey, isNotNull);
    }
  });

  test('a jittered copy (noise +/-0.05) is accepted at normal difficulty', () {
    final rnd = math.Random(7);
    for (final MapEntry(:key, :value) in all.entries) {
      for (var trial = 0; trial < 3; trial++) {
        final jittered = [
          for (final p in value.points)
            P(p.x + (rnd.nextDouble() * 2 - 1) * 0.05,
                p.y + (rnd.nextDouble() * 2 - 1) * 0.05),
        ];
        final r = evaluateTrace(jittered, value);
        expect(r.accepted, isTrue, reason: '$key $r');
      }
    }
  });

  test('speed does not matter: sparse and dense samplings agree', () {
    final s = strokesFor('s', LetterStyle.capitale).single;
    final sparse = [
      for (var i = 0; i < s.points.length; i += 4) s.points[i],
      s.end,
    ];
    expect(evaluateTrace(sparse, s).accepted, isTrue);
  });

  test('starting far from the start point asks to start here', () {
    final l = strokesFor('l', LetterStyle.script).single;
    final half = l.points.sublist(l.points.length ~/ 2);
    final r = evaluateTrace(half, l);
    expect(r.accepted, isFalse);
    expect(r.feedbackKey, TraceFeedback.startHere);
  });

  test('stopping half way asks to complete the stroke', () {
    final c = strokesFor('c', LetterStyle.capitale).single;
    final r = evaluateTrace(c.points.sublist(0, c.points.length ~/ 2), c);
    expect(r.accepted, isFalse);
    expect(r.feedbackKey, TraceFeedback.completeStroke);
  });

  test('ink far away from the path asks to stay on the path', () {
    final l = strokesFor('l', LetterStyle.script).single;
    final shifted = [for (final p in l.points) P(p.x + 0.3, p.y)];
    final r = evaluateTrace(shifted, l);
    expect(r.feedbackKey, TraceFeedback.stayOnPath);
  });

  test('empty trace is rejected', () {
    final l = strokesFor('l', LetterStyle.script).single;
    expect(evaluateTrace(const [], l).accepted, isFalse);
  });
}
