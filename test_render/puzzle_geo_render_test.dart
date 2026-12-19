// Puzzle géométrique (lots 04E et 11) : pièces de bois de toutes les formes,
// dans le plateau puis posées dans leur ombre. Contrôle visuel, hors suite.
//   OUT=/tmp/puzzle W=390 H=844 : une image par dessin, avant et après pose
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/shapes_mechanic.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/ui/graphics/graphic_image.dart';

import '../test/mechanics2/fake_bridge2.dart';

const out = String.fromEnvironment('OUT', defaultValue: '/tmp/puzzle');
const vw = int.fromEnvironment('W', defaultValue: 390);
const vh = int.fromEnvironment('H', defaultValue: 844);

const _pictures = {
  'castle': ['rectangle', 'square', 'square', 'triangle', 'triangle', 'semicircle', 'star'],
  'tree': ['rectangle', 'circle', 'oval', 'oval', 'circle', 'heart'],
  'robot': ['rectangle', 'square', 'circle', 'circle', 'rectangle', 'rectangle', 'hexagon'],
  'unicorn': ['oval', 'circle', 'triangle', 'rectangle', 'rectangle', 'star', 'heart'],
};

void main() {
  testWidgets('puzzle géométrique', (tester) async {
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.runAsync(
      () => Future.wait([for (final id in reg.ids.where((i) => i.startsWith('games/puzzle_geo/'))) reg.decode(id)]),
    );
    final logical = Size(vw.toDouble(), vh.toDouble());
    tester.view.physicalSize = logical * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    Future<void> shot(String name) async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
        await tester.pump(const Duration(milliseconds: 200));
      }
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      final bytes = await tester.runAsync(() async {
        final img = await layer.toImage(Offset.zero & (logical * 2));
        final d = await img.toByteData(format: ui.ImageByteFormat.png);
        img.dispose();
        return d!.buffer.asUint8List();
      });
      File('$out/$name.png').writeAsBytesSync(bytes!);
    }

    Directory(out).createSync(recursive: true);
    for (final e in _pictures.entries) {
      final b = FakeBridge2(
        ShapePuzzleExercise(prompt: 'p', skills: const ['math.formes'], shapes: e.value, picture: e.key),
        activityId: 'puzzle_geo',
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            fit: StackFit.expand,
            children: [
              GraphicImage('games/puzzle_geo/puzzle_geo_fond', fit: BoxFit.cover, fallback: (_) => const SizedBox()),
              MediaQuery(
                data: MediaQueryData(size: logical),
                child: Overlay(
                  key: ValueKey(e.key),
                  initialEntries: [OverlayEntry(builder: (_) => ShapesMechanic(bridge: b))],
                ),
              ),
            ],
          ),
        ),
      );
      await shot('${e.key}_plateau');
      // Toutes les pièces posées dans leur ombre.
      for (var i = e.value.length - 1; i >= 0; i--) {
        await tester.tap(find.byKey(ValueKey('piece_$i')));
        await tester.pump();
        await tester.tapAt(tester.getCenter(find.byKey(ValueKey('slot_$i'))));
        await tester.pump(const Duration(milliseconds: 400));
      }
      await shot('${e.key}_pose');
    }
  });
}
