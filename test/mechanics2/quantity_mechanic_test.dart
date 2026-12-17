import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/bridge.dart';
import 'package:royaume_kenza/games/mechanics/quantity_mechanic.dart';

import 'fake_bridge2.dart';

QuantityExercise basketEx({int target = 3, int initial = 0}) => QuantityExercise(
  prompt: 'Mets des pommes dans le panier.',
  skills: const ['math.quantite_10'],
  target: target,
  prop: 'apple',
  initial: initial,
  stimulus: Face(text: '$target'),
);

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pump();
}

void main() {
  for (final size in [phone, tablet]) {
    testWidgets('basket: put 3 apples then validate ($size)', (tester) async {
      final b = FakeBridge2(basketEx());
      await pumpHost(tester, QuantityMechanic(bridge: b), size: size);
      for (var i = 0; i < 3; i++) {
        await tapKey(tester, 'reserve_0');
      }
      expect(find.byKey(const ValueKey('basket_2')), findsOneWidget);
      expect(b.sounds.where((s) => s == 'apple_drop').length, 3);
      await tapKey(tester, 'quantity_validate');
      expect(b.submits, [(true, '3')]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('merchant: pay 7 with 5 + 2 ($size)', (tester) async {
      final b = FakeBridge2(
        const QuantityExercise(
          prompt: 'Paie 7 étoiles.',
          skills: ['math.monnaie'],
          target: 7,
          prop: 'coin1',
          tokens: [1, 2, 5],
          stimulus: Face(text: '7'),
        ),
        activityId: 'marchand',
      );
      await pumpHost(tester, QuantityMechanic(bridge: b), size: size);
      await tapKey(tester, 'purse_5');
      await tapKey(tester, 'purse_1');
      expect(find.byKey(const ValueKey('counter_1')), findsOneWidget);
      // Reprendre la pièce de 1, donner une pièce de 2.
      await tapKey(tester, 'counter_1');
      await tapKey(tester, 'purse_2');
      expect(b.sounds.where((s) => s == 'coin').length, 3);
      await tapKey(tester, 'quantity_validate');
      expect(b.submits, [(true, '7')]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('wrong count: retry keeps the basket, then correct', (tester) async {
    final b = FakeBridge2(basketEx());
    await pumpHost(tester, QuantityMechanic(bridge: b));
    await tapKey(tester, 'reserve_0');
    await tapKey(tester, 'reserve_0');
    await tapKey(tester, 'quantity_validate');
    await tester.pump(const Duration(milliseconds: 500));
    expect(b.submits, [(false, '2')]);
    expect(find.byKey(const ValueKey('basket_1')), findsOneWidget);
    await tapKey(tester, 'reserve_0');
    await tapKey(tester, 'quantity_validate');
    expect(b.submits.last, (true, '3'));
  });

  testWidgets('subtraction: initial objects can be taken out', (tester) async {
    final b = FakeBridge2(basketEx(target: 2, initial: 5));
    await pumpHost(tester, QuantityMechanic(bridge: b));
    expect(find.byKey(const ValueKey('basket_4')), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tapKey(tester, 'basket_0');
    }
    await tapKey(tester, 'quantity_validate');
    expect(b.submits, [(true, '2')]);
  });

  testWidgets('drag an apple into the basket', (tester) async {
    final b = FakeBridge2(basketEx(target: 1));
    await pumpHost(tester, QuantityMechanic(bridge: b));
    final from = tester.getCenter(find.byKey(const ValueKey('reserve_0')));
    final to = tester.getCenter(find.byKey(const ValueKey('quantity_validate'))) - const Offset(0, 120);
    final g = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 50));
    await g.moveBy(const Offset(0, 30));
    await tester.pump();
    await g.moveTo(to);
    await tester.pump();
    await g.up();
    await tester.pump();
    expect(find.byKey(const ValueKey('basket_0')), findsOneWidget);
  });

  testWidgets('reveal animates to the correct count', (tester) async {
    final b = FakeBridge2(basketEx(target: 4), verdicts: [Verdict.reveal]);
    await pumpHost(tester, QuantityMechanic(bridge: b));
    await tapKey(tester, 'reserve_0');
    await tapKey(tester, 'quantity_validate');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.byKey(const ValueKey('basket_3')), findsOneWidget);
    expect(find.byKey(const ValueKey('basket_4')), findsNothing);
  });
}
