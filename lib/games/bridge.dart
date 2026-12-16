/// Contrat entre l'hôte de jeu (consignes, Luna, enregistrement, récompenses)
/// et les moteurs de mécanique (rendu et interactions).
library;

import 'package:flutter/foundation.dart';

import '../app/themes.dart';
import '../core/pedagogy/exercise.dart';
import 'activities.dart';

enum Verdict {
  /// Bonne réponse : la mécanique joue son animation de réussite.
  correct,

  /// Mauvaise réponse : réessayer (la mécanique peut griser le choix).
  retry,

  /// Après plusieurs essais : la mécanique montre la bonne réponse.
  reveal,
}

abstract class GameBridge {
  Exercise get exercise;
  ActivityDef get activity;
  KingdomTheme get theme;
  bool get reduceMotion;
  bool get coloredSyllables;

  /// Nombre d'indices demandés pour l'exercice en cours (aide visuelle possible).
  ValueListenable<int> get hintLevel;

  /// Choix sélectionné par la voix (index), à refléter visuellement.
  ValueListenable<int?> get voiceSelection;

  /// Réponse unique (mécaniques à choix). L'hôte gère Luna et l'enregistrement.
  Future<Verdict> submit(bool correct, {String? confusedWith, String? response});

  /// Erreur intermédiaire d'une mécanique composée (tri, labyrinthe, memory…).
  void mistake({String? confusedWith});

  /// Fin d'une mécanique composée : enregistre une réponse globale.
  void finish({int errors = 0, bool assisted = false});

  /// Prononce un segment (mot, son, consigne) — respecte les réglages audio.
  Future<void> speak(String segment);

  void sfx(String name);

  /// Syllabes écrites de l'item principal (aide « syllabes colorées »).
  List<String>? syllablesOf(String? itemId);
}
