import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/maze_mechanic.dart';

import 'fake_bridge2.dart';

MazeExercise mazeEx() => MazeExercise(
      prompt: 'Marche sur les mots avec le son a.',
      skills: const ['gpc.a'],
      rows: 3,
      cols: 3,
      cells: [for (var i = 0; i < 9; i++) Face(text: 'm$i', speak: 'm$i')],
      path: const [0, 1, 4, 7, 8],
      mode: ReadingMode.listening,
      stimulusSpeak: 'a',
    );

void main() {
  Future<void> tapCell(WidgetTester tester, int i) async {
    await tester.tap(find.byKey(ValueKey('maze_cell_$i')));
    await tester.pump();
  }

  for (final size in [phone, tablet]) {
    testWidgets('walk the path to the castle ($size)', (tester) async {
      final b = FakeBridge2(mazeEx(), activityId: 'labyrinthe');
      await pumpHost(tester, MazeMechanic(bridge: b), size: size);
      // Première touche : on entend le mot ; deuxième : on avance.
      await tapCell(tester, 1);
      expect(b.spoken, ['m1']);
      expect(b.sounds.contains('step'), isFalse);
      await tapCell(tester, 1);
      expect(b.sounds.where((s) => s == 'step').length, 1);
      // Case voisine hors du chemin : erreur douce, Luna reste.
      await tapCell(tester, 2);
      await tapCell(tester, 2);
      expect(b.mistakes.length, 1);
      // Avancer avec le bouton « J'y vais ».
      await tapCell(tester, 4);
      await tester.tap(find.byKey(const ValueKey('maze_go')));
      await tester.pump();
      await tapCell(tester, 7);
      await tapCell(tester, 7);
      expect(b.finishes, isEmpty);
      await tapCell(tester, 8);
      await tapCell(tester, 8);
      expect(b.finishes, [(1, false)]);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('non adjacent cell only speaks', (tester) async {
    final b = FakeBridge2(mazeEx(), activityId: 'labyrinthe');
    await pumpHost(tester, MazeMechanic(bridge: b));
    await tapCell(tester, 8);
    await tapCell(tester, 8);
    expect(b.mistakes, isEmpty);
    expect(b.finishes, isEmpty);
    expect(b.spoken, ['m8', 'm8']);
    b.hint.value = 1;
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
