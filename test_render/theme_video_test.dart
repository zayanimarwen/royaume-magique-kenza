// Vidéo de validation des thèmes (lot 15, vrai moteur de l'application) :
// dans la garde-robe, onglet « Thème du royaume », on touche chaque thème tour
// à tour ; le décor (ciel, premier plan, particules) change aussitôt. Usage :
//   mkfifo /tmp/themes.fifo ; ffmpeg -f rawvideo -pix_fmt rgba -s 780x1688 -r 25 -i /tmp/themes.fifo … &
//   flutter test test_render/theme_video_test.dart --dart-define=FIFO=/tmp/themes.fifo
// ROUTE=/castle : un autre écran, le thème changé par le code entre deux plans.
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
import 'package:royaume_kenza/app/themes.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

import '../test/screens_child/test_app.dart';

const fifo = String.fromEnvironment('FIFO', defaultValue: '/tmp/themes.fifo');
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

const route = String.fromEnvironment('ROUTE', defaultValue: '/wardrobe');
void main() {
  testWidgets('thèmes', (tester) async {
    await tester.runAsync(_fonts);
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.runAsync(
      () => Future.wait([
        for (final id in reg.ids)
          if (id.startsWith('themes/') ||
              id.startsWith('icons/') ||
              id.startsWith('characters/luna/') ||
              id.startsWith('characters/kenza/'))
            reg.decode(id),
      ]),
    );
    final AppController app = await makeApp();
    final logical = Size(vw.toDouble(), vh.toDouble());
    final ratio = dpr.toDouble();
    tester.view.physicalSize = logical * ratio;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: route, routes: appRoutes());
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
    Future<void> settleImages() async {
      for (var i = 0; i < 2; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pump(const Duration(milliseconds: 40));
      }
    }

    Future<void> hold(double s) async {
      for (var i = 0; i < (s * 25).round(); i++) {
        await tester.pump(const Duration(milliseconds: 40));
        sink.writeFromSync(await grab());
      }
    }

    await settleImages();
    final wardrobe = route == '/wardrobe';
    if (wardrobe) {
      final tab = find.byKey(const ValueKey('tab_themes'));
      await tester.ensureVisible(tab);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(tab, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
      await settleImages();
    }
    await hold(1.5);
    for (final id in ['licornes', 'fees', 'sirenes', 'neiges', 'bonbons', 'princesses']) {
      if (wardrobe) {
        final f = find.byKey(ValueKey('theme_$id'));
        await tester.ensureVisible(f);
        await tester.pump(const Duration(milliseconds: 40));
        await tester.tap(f);
      } else {
        app.updateProfile(app.profile.copyWith(themeId: id));
      }
      await tester.pump(const Duration(milliseconds: 40));
      await settleImages();
      await hold(2.6);
    }
    sink.closeSync();
    expect(themeById(app.profile.themeId).id, 'princesses');
  });
}
