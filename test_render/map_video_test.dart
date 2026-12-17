// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
// Vidéo et capture de validation de la carte du royaume (hors suite de tests).
//   mkfifo /tmp/carte.fifo ; ffmpeg -f rawvideo -pix_fmt rgba -s WxH -r 30 -i /tmp/carte.fifo … &
//   flutter test test_render/map_video_test.dart --dart-define=MODE=video --dart-define=FIFO=/tmp/carte.fifo
//   flutter test test_render/map_video_test.dart --dart-define=MODE=full --dart-define=OUT=/tmp/carte_complete.png
// MODE=video : téléphone portrait (W=W, H=H, DPR=DPR), scénario défilement,
// choix d'un lieu (marche de Kenza), entrée dans un jeu, retour Android, tour.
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
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

import '../test/screens_child/test_app.dart';

const mode = String.fromEnvironment('MODE', defaultValue: 'video');
const out = String.fromEnvironment('OUT', defaultValue: '/tmp/carte_complete.png');
const fifo = String.fromEnvironment('FIFO', defaultValue: '/tmp/carte.fifo');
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
  testWidgets('carte $mode', (tester) async {
    await tester.runAsync(_fonts);
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    // Décodage d'avance de toutes les images (l'horloge simulée ne fait pas
    // progresser le décodage réel).
    await tester.runAsync(() => Future.wait([for (final id in reg.ids) reg.decode(id)]));
    for (final id in ['luna_tq', 'kenza_tq']) {
      final rig = reg.rig(id);
      if (rig != null) {
        await tester.runAsync(
          () => Future.wait(
            [
              for (final i in rig.allImages) ...[i, '${i}_gris'],
            ].map(reg.decode),
          ),
        );
      }
    }
    final AppController app = await makeApp();
    final full = mode == 'full';
    final logical = full ? const Size(4300, 1000) : Size(vw.toDouble(), vh.toDouble());
    final ratio = full ? 1.0 : dpr.toDouble();
    tester.view.physicalSize = logical * ratio;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: '/', routes: appRoutes());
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
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
    await tester.pump(const Duration(milliseconds: 100));

    Future<Uint8List> grab(ui.ImageByteFormat f) async {
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      return (await tester.runAsync(() async {
        // La couche racine applique déjà le rapport de pixels : on la rend en
        // pixels physiques, sans le réappliquer.
        final img = await layer.toImage(Offset.zero & (logical * ratio));
        final d = await img.toByteData(format: f);
        img.dispose();
        return d!.buffer.asUint8List();
      }))!;
    }

    if (full) {
      final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      scroll.jumpTo(0);
      await tester.pump(const Duration(milliseconds: 100));
      File(out).writeAsBytesSync(await grab(ui.ImageByteFormat.png));
      // ignore: avoid_print
      print('largeur de carte ${scroll.maxScrollExtent + logical.width}');
      return;
    }

    final sink = File(fifo).openSync(mode: FileMode.writeOnly);
    var frames = 0;
    Future<void> frame() async {
      await tester.pump(const Duration(microseconds: 33333));
      sink.writeFromSync(await grab(ui.ImageByteFormat.rawRgba));
      frames++;
    }

    Future<void> hold(double s) async {
      for (var i = 0; i < (s * 30).round(); i++) {
        await frame();
      }
    }

    ScrollPosition pos() => tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    Future<void> glide(double to, double s) async {
      final from = pos().pixels, n = (s * 30).round();
      for (var i = 1; i <= n; i++) {
        final t = Curves.easeInOut.transform(i / n);
        pos().jumpTo(from + (to - from) * t);
        await frame();
      }
    }

    Future<void> tap(String key) async {
      final f = find.byKey(ValueKey(key));
      expect(f, findsWidgets, reason: key);
      await tester.tap(f.first, warnIfMissed: false);
    }

    // 1. Accueil puis défilement de toute la carte, aller et retour.
    await hold(1.5);
    await glide(pos().maxScrollExtent, 9);
    await hold(0.8);
    await glide(0, 5);
    await hold(0.5);
    // 2. Choix d'un lieu : la forêt des sons (Kenza et Luna y marchent).
    await glide(pos().maxScrollExtent * 0.3, 1.5);
    await tap('place_foret_sons');
    await hold(4);
    // 3. Entrée dans la première activité du lieu, puis retour Android.
    final act = find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key! as ValueKey).value}'.startsWith('act_'));
    if (act.evaluate().isNotEmpty) {
      await tester.tap(act.first, warnIfMissed: false);
      await hold(1.5);
      await tester.tap(act.first, warnIfMissed: false); // 1er toucher = présentation, 2e = jouer
      await hold(2.5);
      // Retour Android : 1er appui = pause, 2e appui = retour à la carte.
      await tester.binding.handlePopRoute();
      await hold(1.8);
      await tester.binding.handlePopRoute();
      await hold(2.5);
    }
    // 4. La tour de Zakaria (T0).
    if (find.byKey(const ValueKey('place_close')).evaluate().isNotEmpty) {
      await tap('place_close');
      await hold(0.5);
    }
    await glide(pos().maxScrollExtent * 0.48, 1.5);
    await tap('place_tour_zakaria');
    await hold(10);
    sink.closeSync();
    // ignore: avoid_print
    print('images $frames');
  });
}
