// Utilitaires de test : vrai AppController sur stockage en mémoire.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/app/app_controller.dart';
import 'package:royaume_kenza/app/providers.dart';
import 'package:royaume_kenza/core/storage/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

dynamic _j(String f) => jsonDecode(File('assets/content/$f').readAsStringSync());

ContentSources diskSources() => ContentSources(
  curriculum: _j('curriculum.json') as Map<String, dynamic>,
  words: [..._j('words.json') as List, ..._j('words_sentences.json') as List],
  pseudo: _j('pseudowords.json') as List,
  sentences: _j('sentences.json') as List,
  stories: _j('stories.json') as List,
  dialogues: _j('dialogues.json') as Map<String, dynamic>,
);

/// Les greffons audio n'existent pas en test : l'AudioManager est construit
/// même avec enableAudio:false et ses AudioPlayer appellent la plateforme.
/// On répond « rien » à tous ces canaux.
void mockAudioChannels() {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final names = [
    'xyz.luan/audioplayers.global',
    'xyz.luan/audioplayers',
    'xyz.luan/audioplayers.global/events',
    for (final id in ['voice', 'music', 'sfx0', 'sfx1', 'sfx2']) 'xyz.luan/audioplayers/events/$id',
    'flutter_tts',
  ];
  for (final n in names) {
    m.setMockMethodCallHandler(MethodChannel(n), (call) async => null);
  }
}

Future<AppController> makeApp() async {
  mockAudioChannels();
  SharedPreferences.setMockInitialValues({});
  final store = await LocalStore.open();
  final app = AppController(store: store, sources: diskSources(), enableAudio: false);
  await app.init();
  // Les scènes d'histoire automatiques sont testées à part
  // (test/story/story_director_test.dart).
  app.autoStoryScenes = false;
  return app;
}

const phone = Size(390, 844);
const tablet = Size(1280, 800);

/// Pompe [screen] à la route [path] avec des routes factices pour les autres.
Future<GoRouter> pumpScreen(
  WidgetTester tester,
  AppController app,
  String path,
  Widget screen, {
  Size size = phone,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  Widget stub(String name) => Scaffold(body: Center(child: Text('ROUTE $name')));
  final paths = ['/', '/onboarding', '/castle', '/garden', '/wardrobe', '/trophies', '/book', '/parents'];
  final router = GoRouter(
    initialLocation: path,
    routes: [
      for (final p in paths) GoRoute(path: p, builder: (_, _) => p == path ? screen : stub(p)),
      GoRoute(path: '/play/:id', builder: (_, s) => stub('/play/${s.pathParameters['id']}')),
      GoRoute(path: '/scene/:id', builder: (_, s) => stub('/scene/${s.pathParameters['id']}')),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appProvider.overrideWith((ref) => app)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  return router;
}

/// Fait avancer les animations sans attendre qu'elles s'arrêtent.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
