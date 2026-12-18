// Vidéo de validation des mini-jeux à choix (vrai moteur de l'application) :
// le jeu s'ouvre, on attend, puis la bonne réponse est donnée comme par la
// voix (voiceSelection) et on filme la réaction (poisson qui saute, bulle qui
// éclate, champignon qui chante…). Usage :
//   mkfifo /tmp/jeux.fifo ; ffmpeg -f rawvideo -pix_fmt rgba -s 780x1688 -r 25 -i /tmp/jeux.fifo … &
//   flutter test test_render/game_video_test.dart --dart-define=FIFO=/tmp/jeux.fifo --dart-define=GAMES=peche_lettres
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
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/activities.dart';
import 'package:royaume_kenza/games/mechanics/choice_mechanic.dart';
import 'package:royaume_kenza/games/mechanics/instruction_mechanic.dart';
import 'package:royaume_kenza/games/mechanics/order_mechanic.dart';
import 'package:royaume_kenza/games/mechanics/quantity_mechanic.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';

import '../test/screens_child/test_app.dart';

const fifo = String.fromEnvironment('FIFO', defaultValue: '/tmp/scene.fifo');
const games = String.fromEnvironment('GAMES', defaultValue: 'peche_lettres,bulles,foret_rimes,mot_disparu');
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
  testWidgets('jeux', (tester) async {
    await tester.runAsync(_fonts);
    final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
    AssetRegistry.current.value = reg!;
    await tester.runAsync(() => Future.wait([for (final id in reg.ids) reg.decode(id)]));
    final AppController app = await makeApp();
    // Profil un peu avancé : tous les jeux de lecture sont ouverts.
    app.engine.model.introducedReadingCount = 16;
    // Pour filmer les jeux d'écriture et de compréhension plus avancés.
    for (final p in [
      'comp.orale',
      'write.encode_syllabe',
      'write.encode_mot',
      // Marchand et pont des calculs : l'addition jusqu'à 10 est ouverte.
      'math.decomposer_10',
      'math.addition_10',
    ]) {
      app.engine.model.state(p).parentMarkedKnown = true;
    }
    final logical = Size(vw.toDouble(), vh.toDouble());
    final ratio = dpr.toDouble();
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
    final shotAt = {for (final s in shots.split(',').where((s) => s.isNotEmpty)) int.parse(s)};
    Future<void> frame() async {
      await tester.pump(const Duration(milliseconds: 40));
      sink.writeFromSync(await grab(ui.ImageByteFormat.rawRgba));
      if (shotAt.contains(frames)) {
        File('/tmp/jeu_shot_$frames.png').writeAsBytesSync(await grab(ui.ImageByteFormat.png));
      }
      frames++;
    }

    Future<void> hold(double s) async {
      for (var i = 0; i < (s * 25).round(); i++) {
        await frame();
      }
    }

    for (final id in games.split(',')) {
      router.go('/play/$id');
      await hold(3);
      final f = find.byType(ChoiceMechanic);
      if (f.evaluate().isNotEmpty) {
        final m = tester.widget<ChoiceMechanic>(f.first);
        final ex = m.bridge.exercise as ChoiceExercise;
        final good = ex.choices.indexWhere((c) => c.correct);
        final voice = m.bridge.voiceSelection as ValueNotifier<int?>;
        // Pont : une mauvaise planche d'abord, pour filmer le « plouf ».
        if (id == 'pont_calculs') {
          voice.value = ex.choices.indexWhere((c) => !c.correct);
          await hold(2);
        }
        voice.value = good;
      }
      // Escaliers et autres jeux à ranger : on pose les pièces dans l'ordre.
      final om = find.byType(OrderMechanic);
      if (om.evaluate().isNotEmpty && id == 'escaliers') {
        final ex = tester.widget<OrderMechanic>(om.first).bridge.exercise as OrderExercise;
        for (final p in ex.pieces) {
          final t = find.text(p.text ?? '');
          if (t.evaluate().isEmpty) continue;
          await tester.tap(t.last, warnIfMissed: false);
          await hold(0.8);
        }
      }
      // Panier et marchand : on met juste le bon nombre, puis « Valider ».
      final qm = find.byType(QuantityMechanic);
      if (qm.evaluate().isNotEmpty) {
        final mb = tester.widget<QuantityMechanic>(qm.first).bridge;
        final ex = mb.exercise as QuantityExercise;
        Future<void> tapKey(String k) async {
          final f = find.byKey(ValueKey(k));
          if (f.evaluate().isEmpty) return;
          await tester.tap(f.first, warnIfMissed: false);
          await hold(0.5);
        }

        if (mb.activity.skin == Skin.merchant) {
          var left = ex.target;
          for (final v in [5, 2, 1].where(ex.tokens.contains)) {
            while (left >= v) {
              await tapKey('purse_$v');
              left -= v;
            }
          }
        } else {
          final diff = ex.target - ex.initial;
          for (var k = 0; k < diff.abs(); k++) {
            await tapKey(diff > 0 ? 'reserve_0' : 'basket_0');
          }
        }
        await hold(0.6);
        await tapKey('quantity_validate');
      }
      // Puzzle géométrique : chaque pièce dans son ombre (pièce i ↔ ombre i).
      for (var k = 0; k < 12 && find.byKey(ValueKey('piece_$k')).evaluate().isNotEmpty; k++) {
        await tester.tap(find.byKey(ValueKey('piece_$k')), warnIfMissed: false);
        await hold(0.5);
        await tester.tapAt(tester.getCenter(find.byKey(ValueKey('slot_$k'))));
        await hold(0.7);
      }
      // Memory : deux cartes retournées.
      if (find.byKey(const ValueKey('pairs-card-0')).evaluate().isNotEmpty) {
        for (final k in [0, 1]) {
          await tester.tap(find.byKey(ValueKey('pairs-card-$k')), warnIfMissed: false);
          await hold(0.6);
        }
      }
      // Ordres de la reine : les objets dans l'ordre demandé.
      final im = find.byType(InstructionMechanic);
      if (im.evaluate().isNotEmpty) {
        final ex = tester.widget<InstructionMechanic>(im.first).bridge.exercise as InstructionExercise;
        for (final step in ex.steps) {
          await tester.tap(find.byKey(ValueKey('instr_${ex.objects.indexOf(step)}')), warnIfMissed: false);
          await hold(0.8);
        }
      }
      // Histoires : on tourne deux pages (couverture → page 1 → page 2).
      final next = find.byIcon(Icons.arrow_forward_rounded);
      if (id == 'histoires' && next.evaluate().isNotEmpty) {
        for (var k = 0; k < 2; k++) {
          await tester.tap(next.first, warnIfMissed: false);
          await hold(2);
        }
      }
      await hold(3);
      if (shotAt.isNotEmpty) File('/tmp/jeu_end_$id.png').writeAsBytesSync(await grab(ui.ImageByteFormat.png));
      router.go('/');
      await hold(0.4);
    }
    sink.closeSync();
    debugPrint('images : $frames');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
