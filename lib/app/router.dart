/// Navigation (GoRouter). Côté enfant : carte, jeu, château, jardin,
/// garde-robe, trophées. Côté parent : derrière la porte protégée.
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
import '../screens/parents/parents_home.dart';

GoRouter buildRouter({required bool onboarded}) => GoRouter(
      initialLocation: onboarded ? '/' : '/onboarding',
      routes: [
        GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
        GoRoute(
          path: '/play/:id',
          builder: (_, s) => GameScreen(key: ValueKey(s.uri.toString()), activityId: s.pathParameters['id']!),
        ),
        GoRoute(path: '/castle', builder: (_, __) => const CastleScreen()),
        GoRoute(path: '/garden', builder: (_, __) => const GardenScreen()),
        GoRoute(path: '/wardrobe', builder: (_, __) => const WardrobeScreen()),
        GoRoute(path: '/trophies', builder: (_, __) => const TrophiesScreen()),
        GoRoute(path: '/parents', builder: (_, __) => const ParentGateScreen()),
        GoRoute(path: '/parents/home', builder: (_, __) => const ParentsHome()),
      ],
    );
