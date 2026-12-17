import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:royaume_kenza/app/themes.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/activities.dart';
import 'package:royaume_kenza/games/bridge.dart';

/// Pont de jeu factice : enregistre tous les appels des mécaniques.
class FakeBridge implements GameBridge {
  FakeBridge(this.exercise, {required String activityId, this.reduceMotion = false, this.coloredSyllables = false})
    : activity = activities.firstWhere((a) => a.id == activityId);

  @override
  final Exercise exercise;
  @override
  final ActivityDef activity;
  @override
  KingdomTheme get theme => kingdomThemes.first;
  @override
  final bool reduceMotion;
  @override
  final bool coloredSyllables;

  final ValueNotifier<int> hints = ValueNotifier(0);
  final ValueNotifier<int?> voice = ValueNotifier(null);
  @override
  ValueListenable<int> get hintLevel => hints;
  @override
  ValueListenable<int?> get voiceSelection => voice;

  final List<bool> submits = [];
  final List<String?> mistakes = [];
  final List<({int errors, bool assisted})> finishes = [];
  final List<String> spoken = [];
  final List<String> sounds = [];

  @override
  Future<Verdict> submit(bool correct, {String? confusedWith, String? response}) async {
    submits.add(correct);
    return correct ? Verdict.correct : Verdict.retry;
  }

  @override
  void mistake({String? confusedWith}) => mistakes.add(confusedWith);

  @override
  void finish({int errors = 0, bool assisted = false}) => finishes.add((errors: errors, assisted: assisted));

  @override
  Future<void> speak(String segment) async => spoken.add(segment);

  @override
  void sfx(String name) => sounds.add(name);

  @override
  List<String>? syllablesOf(String? itemId) => null;
}

const phone = Size(360, 640);
const tablet = Size(1280, 800);

/// Monte une mécanique à la taille d'écran donnée (pixels logiques).
Future<void> pumpMechanic(WidgetTester tester, Widget child, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: KeyedSubtree(key: UniqueKey(), child: child),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

/// Avance le temps (les décors animent sans fin : jamais pumpAndSettle).
Future<void> settle(WidgetTester tester, [int ms = 600]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
