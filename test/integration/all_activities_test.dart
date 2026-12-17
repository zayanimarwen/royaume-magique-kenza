// Intégration : chaque activité se lance dans le vrai GameScreen, avec le
// vrai contrôleur et les vrais contenus, sans exception ni débordement.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/app/app_controller.dart';
import 'package:royaume_kenza/app/providers.dart';
import 'package:royaume_kenza/games/activities.dart';
import 'package:royaume_kenza/games/game_screen.dart';

import '../screens_child/test_app.dart';

void main() {
  final unavailable = <String>[];

  Future<AppController> advancedApp() async {
    final app = await makeApp();
    for (final id in app.curriculum.skills.keys) {
      app.markKnown(id, true);
    }
    return app;
  }

  test('profil avancé : chaque activité produit une séance complète', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final app = await advancedApp();
    final gaps = <String>[];
    for (final def in activities) {
      final raw = def.candidates(app.engine, parentReadAloud: false);
      final ok = app.candidatesFor(def);
      expect(ok, isNotEmpty, reason: '${def.id} : aucune compétence générable');
      for (final c in raw) {
        if (!ok.contains(c)) gaps.add('${def.id}/$c');
      }
      for (var k = 0; k < 6; k++) {
        final run = app.startActivity(def);
        expect(run, isNotNull, reason: def.id);
        expect(run!.exercises.length, def.rounds, reason: '${def.id}/${run.pick.skillId}');
      }
    }
    // ignore: avoid_print
    print('Compétences écartées faute de contenus (${gaps.length}) : $gaps');
  });

  for (final def in activities) {
    for (final (label, size, advanced) in [('neuf', phone, false), ('neuf', tablet, false), ('avancé', phone, true)]) {
      testWidgets('${def.id} (${def.mechanic.name}) démarre, profil $label, $size', (tester) async {
        final app = advanced ? await advancedApp() : await makeApp();
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final router = GoRouter(
          initialLocation: '/play/${def.id}',
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(body: Text('HOME')),
            ),
            GoRoute(
              path: '/play/:id',
              builder: (_, s) => GameScreen(activityId: s.pathParameters['id']!),
            ),
          ],
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appProvider.overrideWith((ref) => app)],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 250));
        }
        expect(tester.takeException(), isNull);
        expect(find.textContaining('en cours de développement'), findsNothing);
        if (find.textContaining('pas encore disponible').evaluate().isNotEmpty) {
          if (advanced) fail('${def.id} indisponible pour un profil avancé');
          if (size == phone) unavailable.add(def.id);
        }
        // Démonte proprement (timers d'animation).
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      });
    }
  }

  tearDownAll(() {
    // ignore: avoid_print
    print('Activités indisponibles pour un profil neuf : $unavailable');
  });
}
