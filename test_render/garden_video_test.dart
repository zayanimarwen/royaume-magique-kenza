// Vidéo de validation du jardin illustré (lot 12, vrai moteur de
// l'application) : on choisit un élément dans la palette, on touche la pelouse,
// la motte apparaît puis la pousse ; les papillons battent des ailes. Usage :
//   mkfifo /tmp/jardin.fifo ; ffmpeg -f rawvideo -pix_fmt rgba -s 780x1688 -r 25 -i /tmp/jardin.fifo … &
//   flutter test test_render/garden_video_test.dart --dart-define=FIFO=/tmp/jardin.fifo
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/app/app_controller.dart';
import 'package:royaume_kenza/app/providers.dart';
import 'package:royaume_kenza/app/router.dart';
import 'package:royaume_kenza/core/rewards/rewards.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

import '../test/screens_child/test_app.dart';

const fifo = String.fromEnvironment('FIFO', defaultValue: '/tmp/jardin.fifo');
const vw = int.fromEnvironment('W', defaultValue: 390);
const vh = int.fromEnvironment('H', defaultValue: 844);
const dpr = int.fromEnvironment('DPR', defaultValue: 2);

Future<void> _fonts() async {
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await l.load();
  }

  await load('Andika', ['assets/fonts/Andika-Regular.ttf', 'assets/fonts/Andika-Bold.ttf']);
  await load('Fredoka', ['assets/fonts/Fredoka.ttf']);
  final root = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/sdk/flutter';
  final mi = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (mi.existsSync()) await load('MaterialIcons', [mi.path]);
}

void main() {
  testWidgets('jardin', (tester) async {
    await tester.runAsync(_fonts);
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.runAsync(
      () => Future.wait([
        for (final id in reg.ids)
          if (id.startsWith('jardin/') || id.startsWith('characters/luna/')) reg.decode(id),
      ]),
    );
    final AppController app = await makeApp();
    // Quelques éléments déjà plantés, dont deux papillons.
    for (final (p, x, y) in const [
      ('tree', 0.14, 0.08),
      ('flower_arch', 0.55, 0.02),
      ('butterfly', 0.82, 0.35),
      ('heart', 0.1, 0.55),
      ('butterfly', 0.3, 0.7),
    ]) {
      app.rewards.garden.add(GardenItem(p, x, y));
    }
    app.rewards.earn(40);
    final logical = Size(vw.toDouble(), vh.toDouble());
    final ratio = dpr.toDouble();
    tester.view.physicalSize = logical * ratio;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: '/garden', routes: appRoutes());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appProvider.overrideWith((ref) => app)],
        child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: 'Andika',
            colorScheme: ColorScheme.fromSeed(seedColor: app.theme.primary),
          ),
        ),
      ),
    );
    Future<Uint8List> grab() async {
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      return (await tester.runAsync(() async {
        final img = await layer.toImage(Offset.zero & (logical * ratio));
        final d = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
        img.dispose();
        return d!.buffer.asUint8List();
      }))!;
    }

    final sink = File(fifo).openSync(mode: FileMode.writeOnly);
    Future<void> hold(double s) async {
      for (var i = 0; i < (s * 25).round(); i++) {
        await tester.pump(const Duration(milliseconds: 40));
        sink.writeFromSync(await grab());
      }
    }

    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await hold(2);
    final area = find.byKey(const ValueKey('garden_area'));
    // (élément de la palette, point touché en fraction de la zone de plantation)
    for (final (item, x, y) in const [
      ('jar_papillon', 0.8, 0.9),
      ('jar_citrouille', 0.2, 0.95),
      ('jar_tournesol', 0.62, 0.55),
      ('jar_fontaine', 0.45, 0.78),
    ]) {
      final f = find.byKey(ValueKey('plant_$item'));
      final palette = find.descendant(
        of: find.byKey(const ValueKey('garden_palette')),
        matching: find.byType(Scrollable),
      );
      if (f.evaluate().isEmpty) {
        await tester.scrollUntilVisible(f, 120, scrollable: palette, maxScrolls: 40);
      } else {
        await tester.ensureVisible(f);
      }
      await hold(0.3);
      await tester.tap(f);
      await hold(0.8);
      final box = tester.getRect(area);
      await tester.tapAt(Offset(box.left + x * box.width, box.top + y * box.height));
      await hold(2.2);
    }
    await hold(2);
    sink.closeSync();
    expect(app.rewards.garden.length, 9);
  });
}
