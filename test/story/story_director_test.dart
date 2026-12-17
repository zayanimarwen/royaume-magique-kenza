import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/app/app_controller.dart';
import 'package:royaume_kenza/core/story/story.dart';
import 'package:royaume_kenza/screens/child/home_screen.dart';
import 'package:royaume_kenza/screens/child/scene/scene_player.dart';

import '../screens_child/test_app.dart';

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(f);
  await settle(tester);
}

Future<void> finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  expect(tester.takeException(), isNull);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('les scènes d’arrivée suivent l’ordre de scenes.json', () {
    final json = jsonDecode(File('assets/story/scenes.json').readAsStringSync()) as Map;
    final mondes = (json['mondes'] as Map).cast<String, dynamic>();
    for (final w in storyWorlds) {
      expect(AppController.arrivalSceneOf(w.id), (mondes[w.id] as Map)['scene'], reason: w.id);
      expect(
        (json['scenes'] as Map).containsKey(AppController.arrivalSceneOf(w.id)),
        isFalse,
        reason: 'les arrivées passent par le modèle S_MONDE',
      );
    }
  });

  test('lancement : ouverture une fois, puis repos ou retour de Luna', () async {
    final app = await makeApp();
    app.autoStoryScenes = true;
    final now = DateTime(2026, 12, 18, 9);
    expect(app.launchScene(now, resting: false), 'S00');
    app.markSceneSeen('S00');
    expect(app.launchScene(now, resting: false), isNull, reason: 'aucune séance passée');
    expect(app.launchScene(now, resting: true), 'S18');
    // Après le réveil (S16), le lancement suivant : Zakaria rejoint l'aventure, une fois.
    app.markSceneSeen('S16');
    expect(app.launchScene(now, resting: false), 'S17');
    app.markSceneSeen('S17');
    expect(app.launchScene(now, resting: false), isNull);
    app.autoStoryScenes = false;
    expect(app.launchScene(now, resting: true), isNull);
  });

  test('arrivée dans un monde : une seule fois', () async {
    final app = await makeApp();
    app.autoStoryScenes = true;
    expect(app.arrivalScene('jardin'), 'S01');
    app.markSceneSeen('S01');
    expect(app.arrivalScene('jardin'), isNull);
    expect(app.arrivalScene('ile'), 'S08');
    expect(app.arrivalScene('inconnu'), isNull);
  });

  test('fin de partie : tour, puis clé, puis morceau du sort', () async {
    final app = await makeApp();
    app.autoStoryScenes = true;
    expect(app.storySceneRoute(const [FragmentFound('foret', 1)], sceneForStage), '/scene/S10?monde=foret');
    expect(
      app.storySceneRoute(const [FragmentFound('foret', 3), KeyObtained('foret')], sceneForStage),
      '/scene/S11?monde=foret',
    );
    expect(
      app.storySceneRoute(const [
        FragmentFound('foret', 3),
        KeyObtained('foret'),
        TowerStageChanged(TowerStage.t1),
      ], sceneForStage),
      '/scene/S12',
    );
    // Objet magique (maîtrise) : avant le morceau du sort, après la clé.
    expect(
      app.storySceneRoute(const [FragmentFound('gare', 2), MagicObjectFound('gare')], sceneForStage),
      '/scene/S15?monde=gare',
    );
    expect(
      app.storySceneRoute(const [MagicObjectFound('gare'), KeyObtained('gare')], sceneForStage),
      '/scene/S11?monde=gare',
    );
    // Clé offerte (monde désactivé par le parent) : pas de scène.
    expect(app.storySceneRoute(const [KeyObtained('ile', gifted: true)], sceneForStage), isNull);
    app.autoStoryScenes = false;
    expect(app.storySceneRoute(const [FragmentFound('foret', 1)], sceneForStage), isNull);
    expect(app.storySceneRoute(const [TowerStageChanged(TowerStage.t1)], sceneForStage), '/scene/S12');
  });

  testWidgets('premier lancement : la carte lance la scène d’ouverture', (tester) async {
    HomeScreen.resetLaunchState();
    final app = await makeApp();
    app.autoStoryScenes = true;
    await pumpScreen(tester, app, '/', const HomeScreen());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ROUTE /scene/S00'), findsOneWidget);
    expect(app.rewards.story.scenes, contains('S00'));
    await finish(tester);
  });

  testWidgets('premier passage dans un monde : scène d’arrivée', (tester) async {
    HomeScreen.resetLaunchState();
    final app = await makeApp();
    app.markSceneSeen('S00');
    app.autoStoryScenes = true;
    await pumpScreen(tester, app, '/', const HomeScreen());
    await tapKey(tester, 'place_jardin_lettres');
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('ROUTE /scene/S01'), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
    await finish(tester);
  });
}
