// Bouton retour Android et protection de l'espace parents, avec le vrai
// routeur de l'application.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/app/app_controller.dart';
import 'package:royaume_kenza/app/providers.dart';
import 'package:royaume_kenza/app/router.dart';
import 'package:royaume_kenza/screens/child/castle_screen.dart';
import 'package:royaume_kenza/screens/child/home_screen.dart';
import 'package:royaume_kenza/screens/child/onboarding_screen.dart';
import 'package:royaume_kenza/screens/parents/parent_gate.dart';
import 'package:royaume_kenza/screens/parents/parents_common.dart';
import 'package:royaume_kenza/screens/parents/parents_home.dart';

import '../screens_child/test_app.dart';

Future<(GoRouter, AppController)> pumpApp(WidgetTester tester, String location) async {
  final app = await makeApp();
  app.updateProfile(app.profile.copyWith(onboarded: true));
  tester.view.physicalSize = phone;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(initialLocation: location, redirect: parentsGuard, routes: appRoutes());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appProvider.overrideWith((ref) => app)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await settle(tester);
  return (router, app);
}

/// Simule le bouton retour d'Android.
Future<void> pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}

void main() {
  final quits = <MethodCall>[];
  setUp(() {
    quits.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') quits.add(call);
        return null;
      },
    );
    ParentAccess.revoke();
  });

  testWidgets('château → retour → accueil (l’application reste ouverte)', (tester) async {
    final (router, _) = await pumpApp(tester, '/castle');
    expect(find.byType(CastleScreen), findsOneWidget);
    await pressBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(quits, isEmpty);
  });

  testWidgets('accueil → retour → confirmation ; « Je reste » ne quitte pas', (tester) async {
    await pumpApp(tester, '/');
    await pressBack(tester);
    expect(find.byKey(const ValueKey('quit_dialog')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quit_stay')));
    await settle(tester);
    expect(find.byKey(const ValueKey('quit_dialog')), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(quits, isEmpty);
  });

  testWidgets('accueil → retour → « Quitter » ferme l’application', (tester) async {
    await pumpApp(tester, '/');
    await pressBack(tester);
    await tester.tap(find.byKey(const ValueKey('quit_leave')));
    await settle(tester);
    expect(quits, hasLength(1));
  });

  testWidgets('jeu : premier retour = pause, second retour = carte', (tester) async {
    final (router, _) = await pumpApp(tester, '/play/bulles');
    await pressBack(tester);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/play/bulles', reason: 'en pause, pas quitté');
    await pressBack(tester);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(quits, isEmpty);
    // Démonte proprement (minuteries d'animation et de voix).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('espace parents sans passer la porte → redirigé vers la porte', (tester) async {
    await pumpApp(tester, '/parents/home');
    expect(find.byType(ParentGateScreen), findsOneWidget);
    expect(find.byType(ParentsHome), findsNothing);
  });

  testWidgets('espace parents : retour → jeu, et l’accès est refermé', (tester) async {
    ParentAccess.grant();
    final (router, _) = await pumpApp(tester, '/parents/home');
    expect(find.byType(ParentsHome), findsOneWidget);
    await pressBack(tester);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(ParentAccess.granted, isFalse);
  });

  testWidgets('espace parents : passage en arrière-plan → refermé, retour au jeu', (tester) async {
    ParentAccess.grant();
    final (router, _) = await pumpApp(tester, '/parents/home');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await settle(tester);
    expect(ParentAccess.granted, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(find.byType(ParentsHome), findsNothing);
  });

  testWidgets('accueil initial non terminé : le passage par l’espace parents y ramène', (tester) async {
    final app = await makeApp();
    tester.view.physicalSize = phone;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/onboarding',
      redirect: appRedirect(() => app.profile.onboarded),
      routes: appRoutes(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appProvider.overrideWith((ref) => app)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await settle(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('onb_parent')));
    await settle(tester);
    expect(find.byType(ParentGateScreen), findsOneWidget);
    await pressBack(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    router.go('/');
    await settle(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
