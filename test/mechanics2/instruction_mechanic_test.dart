import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/instruction_mechanic.dart';

import 'fake_bridge2.dart';

void main() {
  const ex = InstructionExercise(
    prompt: 'Touche d’abord le cœur, puis la lune, et enfin la clé.',
    skills: ['comp.consignes'],
    steps: ['coeur', 'lune', 'cle'],
    objects: ['etoile', 'coeur', 'pomme', 'lune', 'cle', 'fleur', 'nuage', 'bonbon'],
  );

  Future<void> tapObj(WidgetTester tester, int i) async {
    await tester.tap(find.byKey(ValueKey('instr_$i')));
    await tester.pump();
  }

  for (final size in [phone, tablet]) {
    testWidgets('follow the queen orders, one mistake keeps progress ($size)', (tester) async {
      final b = FakeBridge2(ex, activityId: 'ordres_reine');
      await pumpHost(tester, InstructionMechanic(bridge: b), size: size);
      await tapObj(tester, 1);
      expect(b.sounds, ['star']);
      expect(find.text('1'), findsOneWidget);
      await tapObj(tester, 0); // l'étoile : pas encore
      expect(b.mistakes.length, 1);
      await tapObj(tester, 1); // retoucher le cœur : ni erreur ni progrès
      expect(b.mistakes.length, 1);
      await tapObj(tester, 3);
      expect(find.text('2'), findsOneWidget);
      await tapObj(tester, 4);
      expect(b.finishes, [(1, false)]);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
    });
  }

  test('every instruction key has a drawing', () {
    for (final k in [
      'etoile',
      'fleur',
      'couronne',
      'coeur',
      'lune',
      'soleil',
      'pomme',
      'cle',
      'coffre',
      'baguette',
      'papillon',
      'champignon',
      'nuage',
      'coquillage',
      'flocon',
      'bonbon',
    ]) {
      expect(instructionPropKinds.containsKey(k), isTrue, reason: k);
    }
  });
}
