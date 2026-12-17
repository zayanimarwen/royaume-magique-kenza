/// Navigation (GoRouter). Côté enfant : carte, jeu, château, jardin,
/// garde-robe, trophées. Côté parent : derrière la porte protégée.
///
/// Les écrans secondaires sont des sous-routes de « / » : la pile de pages
/// est donc [accueil, écran] et le bouton retour Android revient à l'accueil
/// au lieu de fermer l'application. Depuis l'accueil, le retour demande une
/// confirmation (voir `HomeScreen`).
library;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../games/game_screen.dart';
import '../screens/child/castle_screen.dart';
import '../screens/child/garden_screen.dart';
import '../screens/child/home_screen.dart';
import '../screens/child/onboarding_screen.dart';
import '../screens/child/trophies_screen.dart';
import '../screens/child/wardrobe_screen.dart';
import '../screens/parents/parent_gate.dart';
import '../screens/parents/parents_common.dart';
import '../screens/parents/parents_home.dart';

/// Garde de l'espace parents : `/parents/home` exige d'avoir passé la porte
/// (y compris par l'URL ou l'historique du navigateur sur le Web).
String? parentsGuard(BuildContext context, GoRouterState s) =>
    s.matchedLocation == '/parents/home' && !ParentAccess.granted ? '/parents' : null;

List<RouteBase> appRoutes() => [
  GoRoute(
    path: '/',
    builder: (_, _) => const HomeScreen(),
    routes: [
      GoRoute(
        path: 'play/:id',
        builder: (_, s) => GameScreen(key: ValueKey(s.uri.toString()), activityId: s.pathParameters['id']!),
      ),
      GoRoute(path: 'castle', builder: (_, _) => const CastleScreen()),
      GoRoute(path: 'garden', builder: (_, _) => const GardenScreen()),
      GoRoute(path: 'wardrobe', builder: (_, _) => const WardrobeScreen()),
      GoRoute(path: 'trophies', builder: (_, _) => const TrophiesScreen()),
      GoRoute(
        path: 'parents',
        builder: (_, _) => const ParentGateScreen(),
        routes: [GoRoute(path: 'home', builder: (_, _) => const ParentsHome())],
      ),
    ],
  ),
  GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
];

/// Garde complète : espace parents, puis accueil tant que l'accueil initial
/// n'est pas terminé (le parent peut le quitter pour régler l'application :
/// au retour, on reprend l'accueil initial au lieu de le sauter).
GoRouterRedirect appRedirect(bool Function() onboarded) => (context, s) {
  final p = parentsGuard(context, s);
  if (p != null) return p;
  if (s.matchedLocation == '/' && !onboarded()) return '/onboarding';
  return null;
};

GoRouter buildRouter({required bool Function() onboarded}) =>
    GoRouter(initialLocation: onboarded() ? '/' : '/onboarding', redirect: appRedirect(onboarded), routes: appRoutes());
