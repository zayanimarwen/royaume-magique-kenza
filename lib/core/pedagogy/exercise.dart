/// Exercices générés par le moteur, indépendants du rendu.
library;

/// Ce qu'on montre ou fait entendre sur une carte / un élément de jeu.
class Face {
  final String? text; // texte affiché
  final String? picture; // code OpenMoji
  final String? speak; // texte prononcé quand on touche l'élément (null = muet)
  final int? count; // nombre d'objets dessinés
  final String? prop; // objet dessiné (PropKind.name)
  final String? shape; // forme géométrique (GeoShape.name)
  final String? color; // couleur nommée (pour motifs)

  const Face({this.text, this.picture, this.speak, this.count, this.prop, this.shape, this.color});

  String get key => '${text ?? ''}|${picture ?? ''}|${count ?? ''}|${prop ?? ''}|${shape ?? ''}|${color ?? ''}';
}

/// Option de réponse.
class Choice {
  final Face face;
  final bool correct;
  final String? skill; // compétence représentée (pour détecter les confusions)
  final String? itemId;
  const Choice(this.face, {this.correct = false, this.skill, this.itemId});
}

/// Mode d'évaluation de la lecture : jamais d'audio de la réponse en lecture autonome.
enum ReadingMode {
  /// L'enfant lit seule : aucune lecture automatique du mot à décoder, pas d'image.
  autonomous,

  /// Découverte accompagnée : on peut lire et montrer l'image.
  guided,

  /// Discrimination auditive / compréhension orale : l'audio est la consigne.
  listening,
}

sealed class Exercise {
  final String prompt; // consigne lue par Luna
  final List<String> skills; // compétences travaillées
  final String? itemId; // item de contenu principal
  final bool pseudo;
  final ReadingMode mode;
  final String? hint; // indice (texte lu) — ne révèle jamais la réponse
  final String? correction; // explication après erreur
  final String? stimulusSpeak; // son/mot prononcé à l'écoute (bouton « écouter »)
  final Face? stimulus; // élément central (lettre, mot, image, quantité…)

  const Exercise({
    required this.prompt,
    required this.skills,
    this.itemId,
    this.pseudo = false,
    this.mode = ReadingMode.guided,
    this.hint,
    this.correction,
    this.stimulusSpeak,
    this.stimulus,
  });
}

/// Choisir une ou plusieurs bonnes réponses parmi des options.
class ChoiceExercise extends Exercise {
  final List<Choice> choices;
  final bool multiple; // plusieurs bonnes réponses à trouver
  const ChoiceExercise({
    required super.prompt,
    required super.skills,
    required this.choices,
    this.multiple = false,
    super.itemId,
    super.pseudo,
    super.mode,
    super.hint,
    super.correction,
    super.stimulusSpeak,
    super.stimulus,
  });
  int get correctCount => choices.where((c) => c.correct).length;
}

/// Remettre des pièces dans l'ordre (syllabes, lettres, mots, événements, nombres).
class OrderExercise extends Exercise {
  final List<Face> pieces; // dans le BON ordre
  final List<Face> distractors; // pièces en trop (lettres mobiles)
  final String joiner; // '' pour lettres/syllabes, ' ' pour phrases
  final bool showModel; // montrer le modèle (copie) ou non (dictée)
  final List<Face>? fixedPrefix; // éléments déjà placés (syllabe manquante)
  final List<Face>? fixedSuffix;
  const OrderExercise({
    required super.prompt,
    required super.skills,
    required this.pieces,
    this.distractors = const [],
    this.joiner = '',
    this.showModel = false,
    this.fixedPrefix,
    this.fixedSuffix,
    super.itemId,
    super.pseudo,
    super.mode,
    super.hint,
    super.correction,
    super.stimulusSpeak,
    super.stimulus,
  });
}

/// Paires à associer (memory).
class PairsExercise extends Exercise {
  final List<(Face, Face)> pairs;
  const PairsExercise({
    required super.prompt,
    required super.skills,
    required this.pairs,
    super.mode,
    super.hint,
    super.stimulusSpeak,
  });
}

/// Trier des éléments dans des catégories (bacs).
class SortExercise extends Exercise {
  final List<Face> bins;
  final List<(Face, int)> items; // élément, index du bac
  const SortExercise({
    required super.prompt,
    required super.skills,
    required this.bins,
    required this.items,
    super.mode,
    super.hint,
    super.stimulusSpeak,
  });
}

/// Tracer une lettre.
class TraceExercise extends Exercise {
  final String letter;
  final String style; // capitale, script, cursive
  const TraceExercise({
    required super.prompt,
    required super.skills,
    required this.letter,
    required this.style,
    super.hint,
  });
}

/// Manipuler une quantité : mettre N objets, payer N.
class QuantityExercise extends Exercise {
  final int target;
  final String prop; // objet manipulé
  final List<int> tokens; // valeurs disponibles (pièces 1, 2, 5) ; [1] = objets unitaires
  final int maxObjects;
  final int initial; // objets déjà présents (soustraction / complément)
  const QuantityExercise({
    required super.prompt,
    required super.skills,
    required this.target,
    required this.prop,
    this.tokens = const [1],
    this.maxObjects = 10,
    this.initial = 0,
    super.hint,
    super.correction,
    super.stimulus,
  });
}

/// Parcours dans une grille : suivre les cases valides du départ à l'arrivée.
class MazeExercise extends Exercise {
  final int rows, cols;
  final List<Face> cells; // rows*cols
  final List<int> path; // indices du chemin correct (départ -> arrivée)
  const MazeExercise({
    required super.prompt,
    required super.skills,
    required this.rows,
    required this.cols,
    required this.cells,
    required this.path,
    super.mode,
    super.hint,
    super.stimulusSpeak,
  });
}

/// Puzzle de formes : glisser chaque forme dans sa silhouette.
class ShapePuzzleExercise extends Exercise {
  final List<String> shapes; // GeoShape.name
  final String picture; // nom du dessin composé (château, fusée…)
  const ShapePuzzleExercise({
    required super.prompt,
    required super.skills,
    required this.shapes,
    required this.picture,
    super.hint,
  });
}

/// Histoire : pages puis questions (choix) et remise en ordre.
class StoryExercise extends Exercise {
  final String storyId;
  final bool narrated;
  const StoryExercise({
    required super.prompt,
    required super.skills,
    required this.storyId,
    required this.narrated,
    super.itemId,
    super.mode,
  });
}

/// Consignes successives : toucher des objets dans l'ordre.
class InstructionExercise extends Exercise {
  final List<String> steps; // clés d'objets
  final List<String> objects; // objets affichés
  const InstructionExercise({
    required super.prompt,
    required super.skills,
    required this.steps,
    required this.objects,
    super.hint,
  });
}
