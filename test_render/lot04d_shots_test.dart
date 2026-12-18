// Captures de contrôle du lot 04D (vrai moteur des mécaniques, images du
// registre) : tour aux fenêtres allumées, pont réparé, étal avec pièces.
//   flutter test test_render/lot04d_shots_test.dart   → /tmp/l04d_*.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/choice_mechanic.dart';
import 'package:royaume_kenza/games/mechanics/quantity_mechanic.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

import '../test/mechanics/fake_bridge.dart';

Future<void> _fonts() async {
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await l.load();
  }

  await load('Andika', ['assets/fonts/Andika-Regular.ttf', 'assets/fonts/Andika-Bold.ttf']);
}

ChoiceExercise _numbers(List<int> values, int good, {Face? stimulus, String prop = ''}) => ChoiceExercise(
  prompt: 'Choisis.',
  skills: const ['math.quantite_10'],
  stimulus: stimulus,
  choices: [
    for (final v in values)
      Choice(
        Face(text: '$v', prop: prop.isEmpty ? null : prop),
        correct: v == good,
        skill: 'math.quantite_10',
      ),
  ],
);

void main() {
  for (final size in [const Size(390, 844), const Size(1180, 820)]) {
    final tag = size.width < 600 ? 'tel' : 'tab';
    testWidgets('lot 04D $tag', (tester) async {
      await tester.runAsync(_fonts);
      final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
      AssetRegistry.current.value = reg!;
      await tester.runAsync(() => Future.wait([for (final id in reg.ids) reg.decode(id)]));
      Future<void> shot(String name) async {
        final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
        final bytes = await tester.runAsync(() async {
          final img = await layer.toImage(Offset.zero & size);
          final d = await img.toByteData(format: ui.ImageByteFormat.png);
          img.dispose();
          return d!.buffer.asUint8List();
        });
        File('/tmp/l04d_${tag}_$name.png').writeAsBytesSync(bytes!);
      }

      // Les images se décodent en vrai asynchrone : on leur laisse un peu de
      // temps réel à chaque pas.
      Future<void> wait(int ms) async {
        for (var t = 0; t < ms; t += 50) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      // Tour : 7 fenêtres s'allument pour la réponse 7.
      var b = FakeBridge(
        _numbers([6, 7, 9], 7, stimulus: const Face(count: 7, prop: 'crown')),
        activityId: 'nombres_chateau',
      );
      await pumpMechanic(tester, ChoiceMechanic(bridge: b), size);
      await wait(300);
      await shot('tour_avant');
      b.voice.value = 1;
      await wait(2200);
      await shot('tour_7');

      // Pont : une mauvaise planche, puis la bonne posée dans le trou.
      b = FakeBridge(
        _numbers(
          [8, 9, 2],
          8,
          stimulus: const Face(text: '5 + 3'),
          prop: 'bridgePlank',
        ),
        activityId: 'pont_calculs',
      );
      await pumpMechanic(tester, ChoiceMechanic(bridge: b), size);
      await wait(300);
      b.voice.value = 1;
      await wait(500);
      await shot('pont_plouf');
      b.voice.value = 0;
      await wait(1200);
      await shot('pont_repare');

      // Marchand : 7 = 5 + 2 posés sur le comptoir.
      final q = QuantityExercise(
        prompt: 'Paie 7 étoiles.',
        skills: const ['math.monnaie'],
        target: 7,
        prop: 'coin1',
        tokens: const [1, 2, 5],
        maxObjects: 10,
        stimulus: const Face(text: '7'),
      );
      b = FakeBridge(q, activityId: 'marchand');
      await pumpMechanic(tester, QuantityMechanic(bridge: b), size);
      await wait(300);
      for (final k in ['purse_5', 'purse_2']) {
        await tester.tap(find.byKey(ValueKey(k)), warnIfMissed: false);
        await wait(300);
      }
      await shot('marchand');

      // Panier : 7 pommes (rangée rouge puis verte).
      b = FakeBridge(
        QuantityExercise(
          prompt: 'Mets 7 pommes.',
          skills: const ['math.quantite_10'],
          target: 7,
          prop: 'apple',
          maxObjects: 10,
          stimulus: const Face(text: '7'),
        ),
        activityId: 'panier_pommes',
      );
      await pumpMechanic(tester, QuantityMechanic(bridge: b), size);
      await wait(300);
      for (var k = 0; k < 7; k++) {
        await tester.tap(find.byKey(const ValueKey('reserve_0')), warnIfMissed: false);
        await wait(120);
      }
      await shot('panier');
      await tester.pumpWidget(const SizedBox());
    });
  }
}
