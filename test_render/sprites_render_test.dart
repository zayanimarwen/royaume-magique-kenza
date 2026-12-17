// Planche de contrôle visuel des objets illustrés des mini-jeux (lot 04A) dans
// leurs différents états. Hors suite de tests. Usage :
//   flutter test test_render/sprites_render_test.dart --dart-define=OUT=/tmp/sprites
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/games/mechanics/game_sprites.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

const out = String.fromEnvironment('OUT', defaultValue: '/tmp/sprites');
const size = Size(1400, 900);

Future<void> _cap(WidgetTester tester, String name) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final bytes = await tester.runAsync(() async {
    final img = await layer.toImage(Offset.zero & size);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  File('$out/$name.png').writeAsBytesSync(bytes!);
}

Widget _label(String s) => Text(s, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700));

Widget _sheet({required bool popped, required bool eating, required bool happy, required bool rolling}) => Container(
  color: const Color(0xFFB9E3F5),
  padding: const EdgeInsets.all(20),
  child: Wrap(
    spacing: 30,
    runSpacing: 30,
    crossAxisAlignment: WrapCrossAlignment.end,
    children: [
      FishSprite(width: 280, child: _label('ma')),
      BubbleSprite(size: 200, popped: popped, child: _label('ou')),
      MushroomSprite(height: 220, singing: happy),
      DragonSprite(height: 320, eating: eating, happy: happy),
      const SortBasketSprite(size: 200),
      LocomotiveSprite(height: 200, rolling: rolling),
      WagonSprite(width: 260, rolling: rolling, child: _label('pa')),
      WagonSprite(width: 260, dim: true, glow: Colors.amber, child: const SizedBox()),
    ],
  ),
);

void main() {
  testWidgets('planche des objets du lot 04A', (tester) async {
    Directory(out).createSync(recursive: true);
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.runAsync(() => Future.wait(reg.ids.where((i) => i.startsWith('games/')).map(reg.decode)));
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> show(Widget w) async {
      await tester.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, home: Material(child: w)));
    }

    await show(_sheet(popped: false, eating: false, happy: false, rolling: false));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 16));
    await _cap(tester, 'etat_repos');
    await show(_sheet(popped: true, eating: true, happy: false, rolling: true));
    for (final t in [0, 130, 260, 390, 600]) {
      await tester.pump(Duration(milliseconds: t == 0 ? 16 : 130));
      await _cap(tester, 'eclat_$t');
    }
    await show(_sheet(popped: true, eating: false, happy: true, rolling: false));
    await tester.pump(const Duration(milliseconds: 400));
    await _cap(tester, 'etat_content');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
