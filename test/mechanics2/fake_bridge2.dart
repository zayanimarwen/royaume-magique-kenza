import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:royaume_kenza/app/themes.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/games/activities.dart';
import 'package:royaume_kenza/games/bridge.dart';

/// Hôte de jeu factice : enregistre les appels des mécaniques.
class FakeBridge2 implements GameBridge {
  FakeBridge2(this.exercise, {String activityId = 'panier_pommes', this.reduceMotion = false, List<Verdict>? verdicts})
    : activity = activities.firstWhere((a) => a.id == activityId),
      _verdicts = verdicts ?? [];

  @override
  final Exercise exercise;
  @override
  final ActivityDef activity;
  @override
  KingdomTheme get theme => kingdomThemes.first;
  @override
  final bool reduceMotion;
  @override
  bool get coloredSyllables => false;

  final ValueNotifier<int> hint = ValueNotifier(0);
  final ValueNotifier<int?> voice = ValueNotifier(null);
  @override
  ValueListenable<int> get hintLevel => hint;
  @override
  ValueListenable<int?> get voiceSelection => voice;

  final List<Verdict> _verdicts;
  final List<(bool, String?)> submits = [];
  final List<String?> mistakes = [];
  final List<(int, bool)> finishes = [];
  final List<String> spoken = [];
  final List<String> sounds = [];

  @override
  Future<Verdict> submit(bool correct, {String? confusedWith, String? response}) async {
    submits.add((correct, response));
    if (correct) return Verdict.correct;
    return _verdicts.isNotEmpty ? _verdicts.removeAt(0) : Verdict.retry;
  }

  @override
  void mistake({String? confusedWith}) => mistakes.add(confusedWith);

  @override
  void finish({int errors = 0, bool assisted = false}) => finishes.add((errors, assisted));

  @override
  Future<void> speak(String segment) async => spoken.add(segment);

  @override
  void sfx(String name) => sounds.add(name);

  @override
  List<String>? syllablesOf(String? itemId) => null;
}

/// Monte une mécanique dans une surface de taille donnée.
Future<void> pumpHost(dynamic tester, Widget child, {Size size = const Size(360, 640)}) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: Overlay(
          key: UniqueKey(),
          initialEntries: [OverlayEntry(builder: (_) => child)],
        ),
      ),
    ),
  );
  await tester.pump();
}

const phone = Size(360, 640);
const tablet = Size(1280, 800);
