import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/shapes_mechanic.dart';

import 'fake_bridge2.dart';

void main() {
  Future<void> place(WidgetTester tester, int piece, int slot) async {
    await tester.tap(find.byKey(ValueKey('piece_$piece')));
    await tester.pump();
    await tester.tapAt(tester.getCenter(find.byKey(ValueKey('slot_$slot'))));
    await tester.pump();
  }

  for (final size in [phone, tablet]) {
    testWidgets('build the house, one wrong slot first ($size)', (tester) async {
      final b = FakeBridge2(
        const ShapePuzzleExercise(
          prompt: 'Construis la maison.',
          skills: ['math.formes'],
          shapes: ['square', 'triangle', 'rectangle'],
          picture: 'house',
        ),
        activityId: 'puzzle_geo',
      );
      await pumpHost(tester, ShapesMechanic(bridge: b), size: size);
      // Le carré sur l'ombre du toit (triangle) : refusé.
      await place(tester, 0, 1);
      expect(b.mistakes.length, 1);
      expect(find.byKey(const ValueKey('piece_0')), findsOneWidget);
      await place(tester, 0, 0);
      expect(b.sounds.where((s) => s == 'snap').length, 1);
      expect(find.byKey(const ValueKey('piece_0')), findsNothing);
      await place(tester, 1, 1);
      // Toucher une pièce posée : on entend son nom.
      await tester.tapAt(tester.getCenter(find.byKey(const ValueKey('slot_1'))));
      await tester.pump();
      expect(b.spoken.last, 'triangle');
      expect(b.finishes, isEmpty);
      await place(tester, 2, 2);
      expect(b.finishes, [(1, false)]);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every picture lays out all its shapes', (tester) async {
    const pictures = {
      'castle': ['rectangle', 'square', 'square', 'triangle', 'triangle', 'semicircle', 'star'],
      'rocket': ['rectangle', 'triangle', 'circle', 'triangle', 'triangle', 'star'],
      'tree': ['rectangle', 'circle', 'oval', 'oval', 'circle', 'heart'],
      'boat': ['semicircle', 'rectangle', 'triangle', 'triangle', 'circle', 'star'],
      'flower': ['circle', 'rectangle', 'oval', 'oval', 'oval', 'oval', 'heart'],
      'robot': ['rectangle', 'square', 'circle', 'circle', 'rectangle', 'rectangle', 'hexagon'],
      'unicorn': ['oval', 'circle', 'triangle', 'rectangle', 'rectangle', 'star', 'heart', 'diamond'],
    };
    for (final e in pictures.entries) {
      for (final size in [phone, tablet]) {
        final b = FakeBridge2(
          ShapePuzzleExercise(prompt: 'p', skills: const ['math.formes'], shapes: e.value, picture: e.key),
          activityId: 'puzzle_geo',
        );
        await pumpHost(
          tester,
          ShapesMechanic(key: ValueKey('${e.key}$size'), bridge: b),
          size: size,
        );
        for (var i = 0; i < e.value.length; i++) {
          expect(find.byKey(ValueKey('slot_$i')), findsOneWidget, reason: '${e.key} $size $i');
          expect(find.byKey(ValueKey('piece_$i')), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    }
  });
}
