import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/features/tracing/letter_strokes.dart';

void main() {
  final letters = tracingAlphabet.split('');

  ({double minY, double maxY}) extent(List<Stroke> strokes) {
    var minY = 1.0, maxY = 0.0;
    for (final s in strokes) {
      for (final p in s.points) {
        if (p.y < minY) minY = p.y;
        if (p.y > maxY) maxY = p.y;
      }
    }
    return (minY: minY, maxY: maxY);
  }

  test('alphabet has 26 letters and cursive is flagged for review', () {
    expect(tracingAlphabet.length, 26);
    expect(cursiveNeedsTeacherReview, isTrue);
  });

  for (final style in LetterStyle.values) {
    group('${style.name}:', () {
      for (final l in letters) {
        test('$l has valid, dense strokes inside the box', () {
          final strokes = strokesFor(l, style);
          expect(strokes, isNotEmpty);
          for (final s in strokes) {
            expect(s.points.length, greaterThanOrEqualTo(2));
            for (final p in s.points) {
              expect(p.x, inInclusiveRange(0.0, 1.0));
              expect(p.y, inInclusiveRange(0.0, 1.0));
            }
            for (var i = 1; i < s.points.length; i++) {
              expect(s.points[i - 1].distanceTo(s.points[i]),
                  lessThanOrEqualTo(0.05));
            }
          }
        });
      }
    });
  }

  test('upper case lookups work too', () {
    expect(strokesFor('A', LetterStyle.capitale),
        same(strokesFor('a', LetterStyle.capitale)));
    expect(() => strokesFor('é', LetterStyle.script), throwsArgumentError);
  });

  group('plausible sizes', () {
    for (final l in letters) {
      test('capitale $l spans 0.10..0.75', () {
        final e = extent(strokesFor(l, LetterStyle.capitale));
        expect(e.minY, closeTo(0.10, 0.05));
        expect(e.maxY, closeTo(0.75, 0.05));
      });
    }

    const ascenders = 'bdfhklt';
    const descenders = 'gjpqy';
    for (final l in letters) {
      test('script $l sits on the ruled lines', () {
        final body =
            strokesFor(l, LetterStyle.script).where((s) => !s.isDot).toList();
        final e = extent(body);
        if (ascenders.contains(l)) {
          expect(e.minY, lessThanOrEqualTo(0.25));
          expect(e.minY, greaterThanOrEqualTo(0.05));
        } else {
          expect(e.minY, closeTo(0.45, 0.05));
        }
        if (descenders.contains(l)) {
          expect(e.maxY, closeTo(0.95, 0.05));
        } else {
          expect(e.maxY, closeTo(0.75, 0.05));
        }
      });
    }

    const cursiveAscenders = 'bdfhklt';
    const cursiveDescenders = 'fgjpqyz';
    for (final l in letters) {
      test('cursive $l: one joined stroke from the baseline area', () {
        final strokes = strokesFor(l, LetterStyle.cursive);
        final body = strokes.where((s) => !s.isDot).toList();
        final e = extent(body);
        if (cursiveAscenders.contains(l)) {
          expect(e.minY, lessThanOrEqualTo(0.25));
        } else {
          expect(e.minY, closeTo(0.45, 0.06));
        }
        if (cursiveDescenders.contains(l)) {
          expect(e.maxY, greaterThanOrEqualTo(0.88));
        } else {
          expect(e.maxY, closeTo(0.75, 0.05));
        }
        // Main stroke ends with an exit stroke on the right.
        expect(body.first.end.x, greaterThan(0.8));
        // Only dots and crossings are extra strokes.
        expect(strokes.length, 'ijtx'.contains(l) ? 2 : 1);
      });
    }
  });

  test('round letters turn counterclockwise from the top-right', () {
    for (final l in 'acdgoq'.split('')) {
      for (final style in [LetterStyle.script, LetterStyle.cursive]) {
        final pts = strokesFor(l, style).first.points;
        // Starts in the upper right part of the round...
        expect(pts.first.y, lessThan(0.56), reason: '$style $l');
        // ...and first moves to the left (counterclockwise).
        expect(pts[6].x, lessThan(pts.first.x), reason: '$style $l');
      }
    }
  });
}
