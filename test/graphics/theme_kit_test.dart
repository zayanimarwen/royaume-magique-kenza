// Kits des thèmes (lot 15), pictogrammes (lot 16) et identité (lot 14).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/ui/art/scenery.dart';
import 'package:royaume_kenza/ui/design/nav_icon.dart';
import 'package:royaume_kenza/ui/design/theme_kit.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

import 'graphics_engine_test.dart' show MemBundle, img, png, registryWith;

void main() {
  tearDown(() => AssetRegistry.current.value = AssetRegistry.empty);

  const themes = {
    SceneKind.unicorn: 'licornes',
    SceneKind.forest: 'fees',
    SceneKind.mermaid: 'sirenes',
    SceneKind.snow: 'neiges',
    SceneKind.candy: 'bonbons',
  };

  test('manifeste : les 5 kits, les 13 pictogrammes et l\'emblème sont livrés', () {
    final images =
        (jsonDecode(File('assets/graphics/ASSETS_MANIFEST.json').readAsStringSync()) as Map)['images'] as Map;
    for (final t in themes.values) {
      for (final part in ['ciel', 'premier_plan', 'particules']) {
        final id = 'themes/$t/${t}_$part';
        expect(images.containsKey(id), isTrue, reason: id);
        expect(File('assets/graphics/$id.webp').existsSync(), isTrue, reason: id);
      }
      // Ciel opaque ; premier plan transparent, posé en bas de la toile.
      expect((images['themes/$t/${t}_ciel'] as Map)['alpha'], isFalse);
      final fg = images['themes/$t/${t}_premier_plan'] as Map;
      final r = (fg['canvasRect'] as List).cast<num>();
      expect(r[1] + r[3], 1536, reason: t);
    }
    for (final n in navPictograms.values.toSet()) {
      expect(images.containsKey('icons/nav/$n'), isTrue, reason: n);
    }
    expect(images.containsKey('icons/identite/logo_embleme'), isTrue);
  });

  test('kit choisi seulement si son ciel est au registre ; princesses sans kit', () {
    final all = registryWith([for (final t in themes.values) 'themes/$t/${t}_ciel']);
    for (final e in themes.entries) {
      expect(ThemeKit.of(e.key, registry: all)?.id, e.value);
    }
    expect(ThemeKit.of(SceneKind.princess, registry: all), isNull);
    expect(ThemeKit.of(SceneKind.unicorn, registry: registryWith(const [])), isNull);
    expect(ThemeKit.of(SceneKind.snow, registry: all)!.fall, isTrue);
    expect(ThemeKit.of(SceneKind.unicorn, registry: all)!.fall, isFalse);
  });

  for (final size in const [Size(390, 844), Size(844, 390), Size(1280, 800)]) {
    testWidgets('premier plan : collé en bas, couvre toute la largeur $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Premier plan réel : bande du bas de la toile 2048×1536.
      const ids = ['themes/licornes/licornes_ciel', 'themes/licornes/licornes_premier_plan'];
      final files = {for (final id in ids) 'assets/graphics/$id.webp': png};
      final reg = AssetRegistry.fromData(
        manifest: {
          'images': {
            ids[0]: img(ids[0], rect: const [0, 0, 2048, 1536]),
            ids[1]: img(ids[1], rect: const [0, 960, 2048, 576]),
          },
        },
        rigJson: const {},
        sceneJson: const {},
        available: files.keys.toSet(),
        bundle: MemBundle(files),
      );
      final kit = ThemeKit.of(SceneKind.unicorn, registry: reg)!;
      await tester.pumpWidget(
        MaterialApp(
          home: ThemeKitBackdrop(kit: kit, animate: false, registry: reg, child: const SizedBox()),
        ),
      );
      await tester.pump();
      expect(find.byType(ThemeParticles), findsNothing);
      final fg = tester.getRect(find.descendant(of: find.byType(CoverLayer), matching: find.byType(Positioned)));
      expect(fg.bottom, greaterThanOrEqualTo(size.height - 0.5));
      expect(fg.left, lessThanOrEqualTo(0.5));
      expect(fg.right, greaterThanOrEqualTo(size.width - 0.5));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('pictogramme : image si livrée, sinon icône Material', (tester) async {
    final reg = registryWith(const ['icons/nav/nav_pause']);
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          children: [
            NavIcon(Icons.pause_rounded, registry: reg),
            NavIcon(Icons.volume_up_rounded, registry: reg),
            NavIcon(Icons.arrow_forward_rounded, registry: reg),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.pause_rounded), findsNothing);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
    for (final e in tester.widgetList<NavIcon>(find.byType(NavIcon))) {
      expect(tester.getSize(find.byWidget(e)), const Size.square(24));
    }
  });
}
