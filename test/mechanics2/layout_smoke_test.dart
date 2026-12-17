import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/mechanics/instruction_mechanic.dart';
import 'package:royaume_kenza/games/mechanics/maze_mechanic.dart';
import 'package:royaume_kenza/games/mechanics/quantity_mechanic.dart';
import 'package:royaume_kenza/games/mechanics/shapes_mechanic.dart';
import 'package:royaume_kenza/games/mechanics/story_mechanic.dart';

import 'fake_bridge2.dart';
import 'maze_mechanic_test.dart' as maze;
import 'story_mechanic_test.dart' as st;

/// Zones de jeu réelles (sous la barre du haut de l'hôte), animations réduites ou non.
void main() {
  const areas = [Size(344, 520), Size(1264, 690), Size(800, 1180)];
  final builders = <String, Widget Function(bool reduce)>{
    'basket': (r) => QuantityMechanic(
      bridge: FakeBridge2(
        const QuantityExercise(
          prompt: 'p',
          skills: ['s'],
          target: 10,
          prop: 'star',
          initial: 7,
          stimulus: Face(text: '10'),
        ),
        reduceMotion: r,
      ),
    ),
    'merchant': (r) => QuantityMechanic(
      bridge: FakeBridge2(
        const QuantityExercise(
          prompt: 'p',
          skills: ['s'],
          target: 18,
          prop: 'coin1',
          tokens: [1, 2, 5],
          stimulus: Face(text: '18'),
        ),
        activityId: 'marchand',
        reduceMotion: r,
      ),
    ),
    'maze': (r) => MazeMechanic(
      bridge: FakeBridge2(maze.mazeEx(), activityId: 'labyrinthe', reduceMotion: r),
    ),
    'shapes': (r) => ShapesMechanic(
      bridge: FakeBridge2(
        const ShapePuzzleExercise(
          prompt: 'p',
          skills: ['s'],
          shapes: ['oval', 'circle', 'triangle', 'rectangle', 'rectangle', 'star', 'heart'],
          picture: 'unicorn',
        ),
        activityId: 'puzzle_geo',
        reduceMotion: r,
      ),
    ),
    'instructions': (r) => InstructionMechanic(
      bridge: FakeBridge2(
        const InstructionExercise(
          prompt: 'p',
          skills: ['s'],
          steps: ['etoile', 'lune', 'cle', 'coffre'],
          objects: ['etoile', 'coeur', 'pomme', 'lune', 'cle', 'fleur', 'nuage', 'coffre'],
        ),
        activityId: 'ordres_reine',
        reduceMotion: r,
      ),
    ),
    'story': (r) => ProviderScope(
      child: StoryMechanic(
        bridge: FakeBridge2(st.storyEx(false), activityId: 'histoires', reduceMotion: r),
        storyLookup: (_) => st.story,
      ),
    ),
  };
  for (final e in builders.entries) {
    testWidgets('${e.key} lays out without overflow', (tester) async {
      for (final size in areas) {
        for (final reduce in [false, true]) {
          await pumpHost(tester, e.value(reduce), size: size);
          await tester.pump(const Duration(milliseconds: 100));
          expect(tester.takeException(), isNull, reason: '$size reduce=$reduce');
        }
      }
      // Page de l'histoire (texte long) dans chaque zone.
      if (e.key == 'story') {
        for (final size in areas) {
          await pumpHost(tester, e.value(false), size: size);
          await tester.tap(find.byKey(const ValueKey('story_next')));
          await tester.pump(const Duration(milliseconds: 400));
          await tester.tap(find.byKey(const ValueKey('story_next')));
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull, reason: '$size');
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 2));
        }
      }
    });
  }
}
