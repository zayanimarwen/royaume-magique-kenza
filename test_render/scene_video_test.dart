// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
// Vidéo de validation des scènes narratives (lot 03B), hors suite de tests.
//   mkfifo /tmp/scene.fifo ; ffmpeg -f rawvideo -pix_fmt rgba -s (W*DPR)x(H*DPR) -r 25 -i /tmp/scene.fifo … &
//   flutter test test_render/scene_video_test.dart --dart-define=FIFO=/tmp/scene.fifo --dart-define=SCENES=S00,S12
// Sans voix (le choix des voix est en attente) : la bouche de celui qui parle
// suit la piste estimée depuis le texte, celle que l'app utilise avec la
// voix du téléphone.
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
import 'package:royaume_kenza/core/audio/audio_manager.dart';
import 'package:royaume_kenza/core/audio/lipsync.dart';
import 'package:royaume_kenza/core/story/story.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

import '../test/screens_child/test_app.dart';

const fifo = String.fromEnvironment('FIFO', defaultValue: '/tmp/scene.fifo');
const scenes = String.fromEnvironment('SCENES', defaultValue: 'S00,S12,S13,S14,S16');
const shots = String.fromEnvironment('SHOTS', defaultValue: '');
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
  testWidgets('scènes', (tester) async {
    await tester.runAsync(_fonts);
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.runAsync(() => Future.wait([for (final id in reg.ids) reg.decode(id)]));
    final AppController app = await makeApp();
    final logical = Size(vw.toDouble(), vh.toDouble());
    final ratio = dpr.toDouble();
    tester.view.physicalSize = logical * ratio;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    final ids = scenes.split(',');
    const keysFor = {'S00': 0, 'S12': 2, 'S13': 4, 'S14': 6, 'S16': 7, 'visite': 8};
    void setKeys(int n) {
      app.rewards.story.gifted
        ..clear()
        ..addAll(storyWorlds.take(n).map((w) => w.id));
    }

    setKeys(keysFor[ids.first] ?? 0);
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
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    Future<Uint8List> grab(ui.ImageByteFormat f) async {
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      return (await tester.runAsync(() async {
        final img = await layer.toImage(Offset.zero & (logical * ratio));
        final d = await img.toByteData(format: f);
        img.dispose();
        return d!.buffer.asUint8List();
      }))!;
    }

    final sink = File(fifo).openSync(mode: FileMode.writeOnly);
    var frames = 0;
    String? lastLine;
    VisemeTrack? track;
    var lineStart = 0;
    final shotAt = {for (final s in shots.split(',').where((s) => s.isNotEmpty)) int.parse(s)};
    Future<void> frame() async {
      await tester.pump(const Duration(milliseconds: 40));
      // Réplique affichée → piste estimée (le texte, comme pour la voix du
      // téléphone) pour la bouche de celui qui parle.
      final f = find.byKey(const ValueKey('scene_line'));
      final txt = f.evaluate().isEmpty ? null : (f.evaluate().first.widget as Text).data;
      if (txt != lastLine) {
        lastLine = txt;
        track = txt == null ? null : estimateFrench(txt).track;
        lineStart = frames * 40;
      }
      final t = track;
      AudioManager.viseme.value = t == null
          ? ''
          : (frames * 40 - lineStart > t.end ? 'X' : t.at(frames * 40 - lineStart));
      final bytes = await grab(ui.ImageByteFormat.rawRgba);
      sink.writeFromSync(bytes);
      if (shotAt.contains(frames)) {
        File('/tmp/scene_shot_$frames.png').writeAsBytesSync(await grab(ui.ImageByteFormat.png));
      }
      frames++;
    }

    Future<void> hold(double s) async {
      for (var i = 0; i < (s * 25).round(); i++) {
        await frame();
      }
    }

    for (final id in ids) {
      setKeys(keysFor[id] ?? 0);
      router.go('/scene/$id');
      // La scène se termine sur « Fin » : on attend au plus 60 s.
      for (var i = 0; i < 60 * 25; i++) {
        await frame();
        if (find.text('Fin').evaluate().isNotEmpty) break;
      }
      await hold(1.2);
      // ignore: avoid_print
      print('$id fin à ${(frames / 25).toStringAsFixed(1)} s');
    }
    sink.closeSync();
    // ignore: avoid_print
    print('images $frames');
  });
}
