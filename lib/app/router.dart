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
import '../screens/child/scene/scene_player.dart';
import '../screens/child/book_screen.dart';
import '../screens/child/trophies_screen.dart';
import '../screens/child/wardrobe_screen.dart';
import '../screens/parents/parent_gate.dart';
import '../screens/parents/parents_common.dart';
import '../screens/parents/parents_home.dart';
import '../ui/design/fairy.dart';

/// Garde de l'espace parents : `/parents/home` exige d'avoir passé la porte
/// (y compris par l'URL ou l'historique du navigateur sur le Web).
String? parentsGuard(BuildContext context, GoRouterState s) =>
    s.matchedLocation == '/parents/home' && !ParentAccess.granted ? '/parents' : null;

/// Page avec la transition magique du design system.
Page<void> _page(GoRouterState s, Widget child) => CustomTransitionPage<void>(
  key: s.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 380),
  reverseTransitionDuration: const Duration(milliseconds: 260),
  transitionsBuilder: (c, a, sec, w) => fairyTransition(c, a, sec, w, reduced: MediaQuery.of(c).disableAnimations),
);

List<RouteBase> appRoutes() => [
  GoRoute(
    path: '/',
    pageBuilder: (_, s) => _page(s, const HomeScreen()),
    routes: [
      GoRoute(
        path: 'play/:id',
        pageBuilder: (_, s) =>
            _page(s, GameScreen(key: ValueKey(s.uri.toString()), activityId: s.pathParameters['id']!)),
      ),
      GoRoute(path: 'castle', pageBuilder: (_, s) => _page(s, const CastleScreen())),
      GoRoute(path: 'garden', pageBuilder: (_, s) => _page(s, const GardenScreen())),
      GoRoute(path: 'wardrobe', pageBuilder: (_, s) => _page(s, const WardrobeScreen())),
      GoRoute(path: 'trophies', pageBuilder: (_, s) => _page(s, const TrophiesScreen())),
      GoRoute(path: 'book', pageBuilder: (_, s) => _page(s, const BookScreen())),
      GoRoute(
        path: 'scene/:id',
        pageBuilder: (_, s) => _page(
          s,
          ScenePlayerScreen(
            key: ValueKey(s.uri.toString()),
            sceneId: s.pathParameters['id']!,
            world: s.uri.queryParameters['monde'],
          ),
        ),
      ),
      GoRoute(
        path: 'parents',
        pageBuilder: (_, s) => _page(s, const ParentGateScreen()),
        routes: [GoRoute(path: 'home', pageBuilder: (_, s) => _page(s, const ParentsHome()))],
      ),
    ],
  ),
  GoRoute(path: '/onboarding', pageBuilder: (_, s) => _page(s, const OnboardingScreen())),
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
