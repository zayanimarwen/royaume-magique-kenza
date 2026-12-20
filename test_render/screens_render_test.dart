// Captures d'écran de toute l'application (contrôle visuel, hors suite de
// tests). Usage :
//   flutter test test_render/screens_render_test.dart --dart-define=OUT=/tmp/screens
// Chaque écran et chaque activité est rendu en téléphone portrait, téléphone
// paysage, tablette portrait et tablette paysage, avec les vraies polices.
// Les débordements et exceptions sont listés dans OUT/anomalies.txt.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/core/rewards/rewards.dart';
import 'package:royaume_kenza/ui/graphics/graphic_image.dart';
import 'package:royaume_kenza/app/app_controller.dart';
import 'package:royaume_kenza/app/providers.dart';
import 'package:royaume_kenza/app/router.dart';
import 'package:royaume_kenza/games/activities.dart';
import 'package:royaume_kenza/screens/parents/parents_common.dart';
import 'package:royaume_kenza/ui/graphics/asset_registry.dart';
import 'package:royaume_kenza/games/game_screen.dart';
import 'package:royaume_kenza/core/story/story.dart';

import '../test/screens_child/test_app.dart';

const out = String.fromEnvironment('OUT', defaultValue: '/tmp/screens');
const only = String.fromEnvironment('ONLY');

Future<void> _fonts() async {
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await l.load();
  }

  await load('Andika', ['assets/fonts/Andika-Regular.ttf', 'assets/fonts/Andika-Bold.ttf']);
  await load('PlaywriteFR', ['assets/fonts/PlaywriteFRModerne.ttf']);
  await load('Fredoka', ['assets/fonts/Fredoka.ttf']);
  final root = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/sdk/flutter';
  final mi = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (mi.existsSync()) await load('MaterialIcons', [mi.path]);
}

void main() {
  const sizes = {
    'tel': Size(390, 844),
    'tel_paysage': Size(844, 390),
    'tablette': Size(800, 1280),
    'tablette_paysage': Size(1280, 800),
  };
  final routes = <String, String>{
    'accueil': '/',
    'chateau': '/castle',
    'jardin': '/garden',
    'garde_robe': '/wardrobe',
    'trophees': '/trophies',
    'livre': '/book',
    'repos': '/',
    'porte_parents': '/parents',
    'parents': '/parents/home',
    'premier_lancement': '/onboarding',
    for (final a in activities) 'jeu_${a.id}': '/play/${a.id}',
    'carte_lieu': '/',
    'carte_catalogue': '/',
    'carte_tour': '/',
    'pause_jeu': '/play/train_syllabes',
    'recompense_jeu': '/play/peche_lettres',
    'themes': '/wardrobe',
  };
  // Touchers rejoués avant la capture (clés des widgets).
  const taps = <String, List<String>>{
    'carte_lieu': ['place_jardin_lettres'],
    'carte_catalogue': ['catalogue_toggle'],
    'carte_tour': ['place_tour_zakaria'],
    'pause_jeu': ['game_pause'],
    'themes': ['tab_themes'],
  };
  final anomalies = StringBuffer();

  setUpAll(() async {
    Directory(out).createSync(recursive: true);
  });
  tearDownAll(() => File('$out/anomalies.txt').writeAsStringSync(anomalies.toString()));

  for (final r in routes.entries) {
    if (only.isNotEmpty && !only.split(',').any(r.key.contains)) continue;
    for (final s in sizes.entries) {
      // SIZES=tel,tablette : seulement ces formats.
      const onlySizes = String.fromEnvironment('SIZES');
      if (onlySizes.isNotEmpty && !onlySizes.split(',').contains(s.key)) continue;
      testWidgets('${r.key} ${s.key}', (tester) async {
        await tester.runAsync(_fonts);
        final reg = await tester.runAsync(() => AssetRegistry.load(rootBundle));
        AssetRegistry.current.value = reg!;
        // Images des personnages décodées d'avance (le décodage réel ne
        // progresse pas sous l'horloge simulée).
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
        // Icônes des activités décodées d'avance, pour la même raison.
        await tester.runAsync(() => Future.wait(reg.ids.where((i) => i.startsWith('icons/')).map(reg.decode)));
        final AppController app = await makeApp();
        // THEME=licornes… : thème du royaume (kit illustré du lot 15).
        const theme = String.fromEnvironment('THEME');
        if (theme.isNotEmpty) {
          app.updateProfile(app.profile.copyWith(themeId: theme));
          await tester.runAsync(() => Future.wait(reg.ids.where((i) => i.startsWith('themes/')).map(reg.decode)));
        }
        // INTRO=n : profil plus avancé (n correspondances introduites), pour voir
        // les jeux encore fermés sur un profil neuf.
        const intro = int.fromEnvironment('INTRO');
        if (intro > 0) app.engine.model.introducedReadingCount = intro;
        // QUEST=n : jeux finis aujourd'hui (quête du jour) ; AWAKE=true :
        // Zakaria réveillé (il lance alors le défi).
        const quest = int.fromEnvironment('QUEST');
        if (quest > 0) {
          final now = DateTime.now();
          app.rewards.counters['quest_day'] = now.year * 10000 + now.month * 100 + now.day;
          app.rewards.counters['quest_today'] = quest;
        }
        if (r.key == 'repos') {
          app.updateParent(app.parent.copyWith(strictCap: true, dailyCapMinutes: 10));
          final now = DateTime.now();
          final ses = app.model.startSession(now.subtract(const Duration(minutes: 15)));
          ses.end = now;
        }
        if (r.key == 'livre') {
          final st = app.rewards.story;
          st.scenes.addAll({'S00', 'S01', 'S02', 'S03', 'S12', 'S16', 'S17'});
          st.fragments.addAll({'jardin.1', 'jardin.2', 'jardin.3', 'gare.1', 'gare.2', 'gare.3'});
          st.magic.add('gare');
        }
        if (r.key == 'trophees') {
          // Une partie des trophées gagnés : médailles en couleur et en gris.
          for (final t in trophies.take(9)) {
            app.rewards.trophiesWon[t.id] = DateTime(2026, 12, 19);
          }
          await tester.runAsync(() => Future.wait(reg.ids.where((i) => i.startsWith('trophees/')).map(reg.decode)));
        }
        if (r.key == 'jardin') {
          // Un jardin garni : les 16 éléments illustrés, du fond vers l'avant.
          const plan = [
            ('tree', 0.12, 0.05),
            ('flower_arch', 0.5, 0.0),
            ('birdhouse', 0.86, 0.08),
            ('sunflower', 0.3, 0.2),
            ('garden_fountain', 0.68, 0.3),
            ('rose_bush', 0.9, 0.38),
            ('heart', 0.08, 0.45),
            ('lantern', 0.45, 0.42),
            ('bench', 0.24, 0.6),
            ('pond', 0.62, 0.62),
            ('butterfly', 0.86, 0.72),
            ('bell', 0.4, 0.75),
            ('mushroom', 0.12, 0.86),
            ('pumpkin', 0.56, 0.92),
            ('shell', 0.75, 0.97),
            ('flower', 0.3, 1.0),
          ];
          for (final (p, x, y) in plan) {
            app.rewards.garden.add(GardenItem(p, x, y));
          }
          app.rewards.earn(20);
          await tester.runAsync(() => Future.wait(reg.ids.where((i) => i.startsWith('jardin/')).map(reg.decode)));
        }
        if (const bool.fromEnvironment('AWAKE')) {
          app.rewards.story.gifted.addAll(storyWorlds.map((w) => w.id));
          app.refreshStory();
        }
        await tester.runAsync(
          () => Future.wait(
            ['characters/luna/luna_tq_tete', 'characters/zakaria/zakaria_tq_tete'].where(reg.has).map(reg.decode),
          ),
        );
        ParentAccess.grant();
        tester.view.physicalSize = s.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final errors = <String>[];
        final old = FlutterError.onError;
        FlutterError.onError = (d) {
          errors.add(d.exceptionAsString().split('\n').first);
          if (const bool.fromEnvironment('VERBOSE')) debugPrint(d.toString());
        };
        final router = GoRouter(initialLocation: r.value, routes: appRoutes());
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appProvider.overrideWith((ref) => app)],
            child: MaterialApp.router(
              routerConfig: router,
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: app.theme.primary,
                  primary: app.theme.primary,
                  secondary: app.theme.secondary,
                ),
                fontFamily: 'Andika',
              ),
            ),
          ),
        );
        // PUMPS=n : durée simulée avant la capture (n × 200 ms, 10 par défaut).
        for (var i = 0; i < const int.fromEnvironment('PUMPS', defaultValue: 10); i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        // Images décodées hors de l'horloge de test.
        // Deux passes : les images demandées après la première (objets posés
        // sur un décor) ont aussi le temps d'être décodées.
        for (var pass = 0; pass < 2; pass++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
          for (var i = 0; i < 3; i++) {
            await tester.pump(const Duration(milliseconds: 200));
          }
        }
        if (const bool.fromEnvironment('VERBOSE')) {
          final ids = find
              .byType(GraphicImage)
              .evaluate()
              .map((e) => (e.widget as GraphicImage).id)
              .where((i) => i.startsWith('games/'))
              .toSet();
          debugPrint('images de jeu : $ids');
        }
        for (final k in taps[r.key] ?? const <String>[]) {
          final f = find.byKey(ValueKey(k));
          if (f.evaluate().isEmpty) {
            errors.add('clé absente : $k');
            continue;
          }
          await tester.ensureVisible(f.first);
          await tester.pump(const Duration(milliseconds: 300));
          await tester.tap(f.first, warnIfMissed: false);
          for (var i = 0; i < 20; i++) {
            await tester.pump(const Duration(milliseconds: 150));
          }
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        if (r.key == 'recompense_jeu') {
          (tester.state(find.byType(GameScreen)) as dynamic).debugShowResult(
            const ActivityResult(3, [], 2, 3, [], [
              FragmentFound('jardin', 3),
              KeyObtained('jardin'),
              TowerStageChanged(TowerStage.t1),
            ]),
          );
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 150));
          }
          // Images de la fenêtre des gains (pictogrammes, château) décodées hors horloge.
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        final view = tester.binding.renderViews.first;
        final layer = view.debugLayer! as OffsetLayer;
        final bytes = await tester.runAsync(() async {
          final img = await layer.toImage(Offset.zero & s.value);
          final data = await img.toByteData(format: ui.ImageByteFormat.png);
          return data!.buffer.asUint8List();
        });
        File('$out/${r.key}__${s.key}.png').writeAsBytesSync(bytes!);
        FlutterError.onError = old;
        final ex = tester.takeException();
        if (ex != null) errors.add('$ex'.split('\n').first);
        if (errors.isNotEmpty) anomalies.writeln('${r.key} ${s.key} : ${errors.toSet().join(' | ')}');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
