/// Aiguillage exercice -> moteur de mécanique.
library;

import 'package:flutter/widgets.dart';

import '../../core/pedagogy/exercise.dart';
import '../bridge.dart';
import 'choice_mechanic.dart';
import 'instruction_mechanic.dart';
import 'maze_mechanic.dart';
import 'order_mechanic.dart';
import 'pairs_mechanic.dart';
import 'quantity_mechanic.dart';
import 'shapes_mechanic.dart';
import 'sort_mechanic.dart';
import 'story_mechanic.dart';
import 'trace_mechanic.dart';

Widget buildMechanic(GameBridge bridge) {
  final ex = bridge.exercise;
  return switch (ex) {
    ChoiceExercise() => ChoiceMechanic(bridge: bridge),
    TraceExercise() => TraceMechanic(bridge: bridge),
    OrderExercise() => OrderMechanic(bridge: bridge),
    PairsExercise() => PairsMechanic(bridge: bridge),
    SortExercise() => SortMechanic(bridge: bridge),
    QuantityExercise() => QuantityMechanic(bridge: bridge),
    MazeExercise() => MazeMechanic(bridge: bridge),
    ShapePuzzleExercise() => ShapesMechanic(bridge: bridge),
    StoryExercise() => StoryMechanic(bridge: bridge),
    InstructionExercise() => InstructionMechanic(bridge: bridge),
  };
}
