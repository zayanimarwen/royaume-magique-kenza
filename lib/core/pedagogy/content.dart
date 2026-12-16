/// Modèles de contenus pédagogiques et statut de validation.
library;

import 'curriculum.dart';

/// Statut de validation d'un contenu, visible dans l'espace parents.
///
/// Seuls les contenus [valide] comptent dans le calcul de maîtrise.
enum ContentStatus {
  aVerifier('À vérifier'),
  controleAuto('Contrôlé automatiquement'),
  valide('Validé manuellement'),
  aCorriger('À corriger');

  final String label;
  const ContentStatus(this.label);
}

enum ContentKind { word, pseudo, syllable, sentence, story }

/// Décomposition d'un item écrit en unités, avec frontières de syllabes.
class Decomposition {
  /// Unités par syllabe écrite.
  final List<List<GraphemeUnit>> syllables;
  const Decomposition(this.syllables);

  List<GraphemeUnit> get units => [for (final s in syllables) ...s];

  /// Texte écrit de chaque syllabe (« cha », « peau »).
  List<String> get writtenSyllables =>
      [for (final s in syllables) s.map((u) => u.letters).join()];

  Set<String> get requiredSkills => {for (final u in units) u.skill};

  /// Compétences de structure syllabique exigées (struct.*).
  Set<String> get structureSkills {
    final out = <String>{};
    for (final syl in syllables) {
      final pattern = syl
          .where((u) => u.type != UnitType.silent)
          .map((u) => u.type == UnitType.vowel ? 'V' : 'C')
          .join();
      if (pattern.isEmpty) continue;
      final v = pattern.indexOf('V');
      if (v < 0) continue;
      final onset = v; // consonnes avant la voyelle
      final coda = pattern.length - v - 1;
      if (onset >= 2) {
        out.add(coda >= 1 ? 'struct.ccvc' : 'struct.ccv');
      } else if (coda >= 1) {
        out.add(onset == 0 ? 'struct.vc' : 'struct.cvc');
      } else {
        out.add('struct.cv');
      }
    }
    return out;
  }

  /// Graphèmes non muets en ordre (pour le jeu des lettres mobiles).
  List<String> get spokenGraphemes =>
      [for (final u in units) if (u.type != UnitType.silent) u.letters];

  static Decomposition parse(String gpcs, Curriculum c) {
    final syls = <List<GraphemeUnit>>[];
    for (final syl in gpcs.split('/')) {
      final units = <GraphemeUnit>[];
      for (final tok in syl.split('.')) {
        if (tok.isEmpty) continue;
        final u = c.units[tok];
        if (u == null) throw FormatException('Unité inconnue « $tok » dans « $gpcs »');
        units.add(u);
      }
      if (units.isNotEmpty) syls.add(units);
    }
    return Decomposition(syls);
  }
}

/// Item écrit : mot, pseudo-mot ou syllabe.
class ReadingItem {
  final String id;
  final String text;
  final ContentKind kind;
  final String gpcs;
  final Decomposition decomposition;
  final String? picture; // code OpenMoji
  final String category;
  final String level;
  final String? ipa;
  final String? note;
  final ContentStatus baseStatus;

  const ReadingItem({
    required this.id,
    required this.text,
    required this.kind,
    required this.gpcs,
    required this.decomposition,
    this.picture,
    this.category = '',
    this.level = 'GS',
    this.ipa,
    this.note,
    this.baseStatus = ContentStatus.controleAuto,
  });

  Set<String> get requiredSkills => {
        ...decomposition.requiredSkills,
        ...decomposition.structureSkills,
      };

  bool get isFunctionWord => category == 'outil';

  ReadingItem copyWith({String? text, String? gpcs, Decomposition? decomposition, String? picture}) =>
      ReadingItem(
        id: id,
        text: text ?? this.text,
        kind: kind,
        gpcs: gpcs ?? this.gpcs,
        decomposition: decomposition ?? this.decomposition,
        picture: picture ?? this.picture,
        category: category,
        level: level,
        ipa: ipa,
        note: note,
        baseStatus: baseStatus,
      );
}

class SentenceQuestion {
  final String prompt;
  final List<String> choices;
  final int answer;
  const SentenceQuestion(this.prompt, this.choices, this.answer);
  factory SentenceQuestion.fromJson(Map<String, dynamic> j) => SentenceQuestion(
        j['prompt'] as String,
        List<String>.from(j['choices'] as List),
        j['answer'] as int,
      );
}

class Sentence {
  final String id;
  final String text;
  final List<String> words;
  final int level;
  final SentenceQuestion? question;
  final ContentStatus baseStatus;
  const Sentence({
    required this.id,
    required this.text,
    required this.words,
    required this.level,
    this.question,
    this.baseStatus = ContentStatus.controleAuto,
  });
}

class StoryPage {
  final String text;
  final String scene;
  const StoryPage(this.text, this.scene);
}

class StoryQuestion {
  final String type;
  final String prompt;
  final List<String> choices;
  final int answer;
  const StoryQuestion(this.type, this.prompt, this.choices, this.answer);
}

class StoryInstruction {
  final String prompt;
  final List<String> steps;
  const StoryInstruction(this.prompt, this.steps);
}

class StoryCharacter {
  final String id;
  final String name;
  final String role;
  const StoryCharacter(this.id, this.name, this.role);
}

class Story {
  final String id;
  final String title;
  final int level;
  final bool listenMode; // true = racontée par Luna, false = à lire
  final String scene;
  final List<StoryCharacter> characters;
  final List<StoryPage> pages;
  final List<StoryQuestion> questions;
  final List<String> events;
  final List<StoryInstruction> instructions;
  final ContentStatus baseStatus;

  const Story({
    required this.id,
    required this.title,
    required this.level,
    required this.listenMode,
    required this.scene,
    required this.characters,
    required this.pages,
    required this.questions,
    required this.events,
    required this.instructions,
    this.baseStatus = ContentStatus.controleAuto,
  });

  factory Story.fromJson(Map<String, dynamic> j) => Story(
        id: j['id'] as String,
        title: j['title'] as String,
        level: j['level'] as int,
        listenMode: j['mode'] == 'listen',
        scene: (j['scene'] ?? 'castle') as String,
        characters: [
          for (final c in (j['characters'] as List? ?? const []))
            StoryCharacter(c['id'] as String, c['name'] as String, (c['role'] ?? '') as String),
        ],
        pages: [
          for (final p in j['pages'] as List) StoryPage(p['text'] as String, (p['scene'] ?? j['scene'] ?? 'castle') as String),
        ],
        questions: [
          for (final q in (j['questions'] as List? ?? const []))
            StoryQuestion((q['type'] ?? 'explicite') as String, q['prompt'] as String,
                List<String>.from(q['choices'] as List), q['answer'] as int),
        ],
        events: List<String>.from(j['events'] as List? ?? const []),
        instructions: [
          for (final i in (j['instructions'] as List? ?? const []))
            StoryInstruction(i['prompt'] as String, List<String>.from(i['steps'] as List)),
        ],
      );
}
