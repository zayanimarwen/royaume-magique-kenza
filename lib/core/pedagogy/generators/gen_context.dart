/// Contexte commun aux générateurs d'exercices.
library;

import 'dart:math' as math;

import '../adaptive_engine.dart';
import '../content.dart';
import '../content_bank.dart';
import '../curriculum.dart';

class GenContext {
  final ContentBank bank;
  final AdaptiveEngine engine;
  final math.Random rng;

  /// Items récemment utilisés (évite les répétitions).
  final Set<String> recentItems;

  GenContext({
    required this.bank,
    required this.engine,
    required this.rng,
    Set<String>? recentItems,
  }) : recentItems = recentItems ?? {};

  Curriculum get curriculum => bank.curriculum;

  late final Set<String> known = engine.knownForDecoding();

  T pickOne<T>(List<T> l) => l[rng.nextInt(l.length)];

  List<T> shuffled<T>(Iterable<T> it) => it.toList()..shuffle(rng);

  /// Sélectionne [n] éléments distincts en privilégiant ceux non récents.
  List<T> pickFresh<T>(List<T> pool, int n, String Function(T) idOf) {
    final fresh = pool.where((e) => !recentItems.contains(idOf(e))).toList()..shuffle(rng);
    final old = pool.where((e) => recentItems.contains(idOf(e))).toList()..shuffle(rng);
    final out = [...fresh, ...old].take(n).toList();
    for (final e in out) {
      recentItems.add(idOf(e));
    }
    return out;
  }

  /// Items jouables (statut non bloquant), validés en premier si évaluation.
  bool playable(ReadingItem i) => bank.isPlayable(i.id);

  /// Mots déchiffrables avec les correspondances introduites.
  List<ReadingItem> decodableWords({bool needPicture = false, String? containing, bool noFunctionWords = true}) =>
      [
        for (final w in bank.words)
          if (playable(w) &&
              engine.decodable(w, known) &&
              (!needPicture || w.picture != null) &&
              (!noFunctionWords || !w.isFunctionWord) &&
              (containing == null || w.decomposition.requiredSkills.contains(containing)))
            w,
      ];

  /// Tous les mots (écoute : la déchiffrabilité n'est pas requise).
  List<ReadingItem> anyWords({bool needPicture = false, String? containing, String? excluding}) => [
        for (final w in bank.words)
          if (playable(w) &&
              !w.isFunctionWord &&
              (!needPicture || w.picture != null) &&
              (containing == null || w.decomposition.requiredSkills.contains(containing)) &&
              (excluding == null || !w.decomposition.requiredSkills.contains(excluding)))
            w,
      ];

  List<ReadingItem> decodablePseudo({String? containing}) => [
        for (final p in bank.pseudoWords)
          if (playable(p) &&
              engine.decodable(p, known) &&
              (containing == null || p.decomposition.requiredSkills.contains(containing)))
            p,
      ];

  List<ReadingItem> decodableSyllables({String? containing}) => [
        for (final s in bank.syllables)
          if (playable(s) &&
              engine.decodable(s, known) &&
              (containing == null || s.decomposition.requiredSkills.contains(containing)))
            s,
      ];

  /// Compétences « proches » pour les distracteurs : confusions observées,
  /// puis confusables du référentiel, puis autres compétences connues.
  List<String> distractorSkills(String skillId, int n, {int difficulty = 2, bool onlyKnown = true}) {
    final s = curriculum.skills[skillId];
    final ordered = <String>[
      ...engine.confusionsOf(skillId),
      if (difficulty >= 2 && s != null) ...s.confusables,
    ];
    final others = curriculum.skills.values
        .where((o) => o.isReading && o.id != skillId && o.ipa.isNotEmpty && o.ipa != s?.ipa)
        .map((o) => o.id)
        .toList()
      ..shuffle(rng);
    ordered.addAll(others);
    final out = <String>[];
    for (final id in ordered) {
      if (id == skillId || out.contains(id)) continue;
      final o = curriculum.skills[id];
      if (o == null || !o.isReading || o.ipa.isEmpty) continue;
      // Même son (an/en, o/au/eau) : jamais distracteur d'une discrimination orale.
      if (s != null && o.ipa == s.ipa) continue;
      if (onlyKnown && !known.contains(id) && difficulty < 3) continue;
      out.add(id);
      if (out.length >= n) break;
    }
    return out;
  }

  /// Graphème principal d'une compétence (« ou », « ch », « é »).
  String graphemeOf(String skillId) {
    final units = curriculum.units.values.where((u) => u.skill == skillId).toList();
    if (units.isEmpty) return curriculum.skills[skillId]?.shortLabel ?? skillId;
    return units.first.letters;
  }

  /// Texte à prononcer pour un son : « le son ou ».
  String soundPhrase(String skillId) => 'le son ${graphemeOf(skillId)}';

  int choicesFor(int difficulty) => switch (difficulty) { 1 => 2, 2 => 3, _ => 4 };
}

/// Clé du clip « mot avec son étiré » (voir docs/AUDIO.md).
String emphasisSpeak(String skillId, String word) => '§emph:$skillId:$word';

/// Clé du clip phonème (prononciation contrôlée).
String phonemeSpeak(String skillId) => '§phoneme:$skillId';

/// Clé d'un pseudo-mot (rendu depuis l'IPA).
String pseudoSpeak(ReadingItem p) => '§ipa:${p.ipa}|${p.text}';
