/// Aiguillage exercice -> moteur de mécanique.
library;

import 'package:flutter/widgets.dart';

import '../../core/pedagogy/exercise.dart';
import '../bridge.dart';
import 'choice_mechanic.dart';
import 'trace_mechanic.dart';

Widget buildMechanic(GameBridge bridge) {
  final ex = bridge.exercise;
  return switch (ex) {
    ChoiceExercise() => ChoiceMechanic(bridge: bridge),
    TraceExercise() => TraceMechanic(bridge: bridge),
    _ => Center(child: Text('Mécanique en cours de développement : ${ex.runtimeType}')),
  };
}
