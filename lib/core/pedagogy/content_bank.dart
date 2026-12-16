/// Banque de contenus : chargement, contrôles automatiques, surcharges parent.
library;

import 'content.dart';
import 'curriculum.dart';

/// Correction ou décision du parent sur un contenu (stockée localement).
class ContentOverride {
  final ContentStatus? status;
  final String? text;
  final String? gpcs;
  final String? comment;
  final bool hasCustomAudio;
  final DateTime updatedAt;

  const ContentOverride({
    this.status,
    this.text,
    this.gpcs,
    this.comment,
    this.hasCustomAudio = false,
    required this.updatedAt,
  });

  ContentOverride copyWith({
    ContentStatus? status,
    String? text,
    String? gpcs,
    String? comment,
    bool? hasCustomAudio,
  }) =>
      ContentOverride(
        status: status ?? this.status,
        text: text ?? this.text,
        gpcs: gpcs ?? this.gpcs,
        comment: comment ?? this.comment,
        hasCustomAudio: hasCustomAudio ?? this.hasCustomAudio,
        updatedAt: DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        if (status != null) 'status': status!.name,
        if (text != null) 'text': text,
        if (gpcs != null) 'gpcs': gpcs,
        if (comment != null) 'comment': comment,
        if (hasCustomAudio) 'audio': true,
        'at': updatedAt.toIso8601String(),
      };

  factory ContentOverride.fromJson(Map<String, dynamic> j) => ContentOverride(
        status: j['status'] == null ? null : ContentStatus.values.byName(j['status'] as String),
        text: j['text'] as String?,
        gpcs: j['gpcs'] as String?,
        comment: j['comment'] as String?,
        hasCustomAudio: j['audio'] == true,
        updatedAt: DateTime.tryParse((j['at'] ?? '') as String) ?? DateTime.now(),
      );
}

/// Anomalie détectée automatiquement.
class ContentAnomaly {
  final String itemId;
  final String message;
  final bool blocking;
  const ContentAnomaly(this.itemId, this.message, {this.blocking = true});
}

/// Entrée générique pour l'outil de validation.
class ReviewEntry {
  final String id;
  final ContentKind kind;
  final String text;
  final String? detail; // décomposition, question…
  final String? audioText; // texte rendu par la voix
  final String? ipa;
  const ReviewEntry(this.id, this.kind, this.text, {this.detail, this.audioText, this.ipa});
}

class ContentBank {
  final Curriculum curriculum;
  final Map<String, ReadingItem> _words = {};
  final Map<String, ReadingItem> _pseudo = {};
  final Map<String, ReadingItem> _syllables = {};
  final Map<String, Sentence> _sentences = {};
  final Map<String, Story> _stories = {};
  final Map<String, List<String>> dialogues;
  final Map<String, ContentOverride> overrides;
  final List<ContentAnomaly> anomalies = [];

  /// Clés audio disponibles (manifeste TTS) — sert au contrôle « audio présent ».
  final Set<String>? audioKeys;
  final String Function(String text)? audioKeyOf;

  ContentBank({
    required this.curriculum,
    required List<dynamic> wordsJson,
    required List<dynamic> pseudoJson,
    required List<dynamic> sentencesJson,
    required List<dynamic> storiesJson,
    required Map<String, dynamic> dialoguesJson,
    Map<String, ContentOverride>? overrides,
    this.audioKeys,
    this.audioKeyOf,
  })  : dialogues = {
          for (final e in dialoguesJson.entries) e.key: List<String>.from(e.value as List),
        },
        overrides = overrides ?? {} {
    _loadReading(wordsJson, ContentKind.word, _words);
    _loadReading(pseudoJson, ContentKind.pseudo, _pseudo);
    _buildSyllables();
    for (final s in sentencesJson) {
      final m = s as Map<String, dynamic>;
      final q = m['question'];
      final sentence = Sentence(
        id: m['id'] as String,
        text: m['text'] as String,
        words: List<String>.from(m['words'] as List),
        level: m['level'] as int,
        question: q == null ? null : SentenceQuestion.fromJson(q as Map<String, dynamic>),
      );
      _sentences[sentence.id] = sentence;
    }
    for (final s in storiesJson) {
      final story = Story.fromJson(s as Map<String, dynamic>);
      _stories[story.id] = story;
    }
    _runChecks();
  }

  void _loadReading(List<dynamic> json, ContentKind kind, Map<String, ReadingItem> into) {
    for (final raw in json) {
      final m = raw as Map<String, dynamic>;
      final id = m['id'] as String;
      final ov = overrides[id];
      final text = ov?.text ?? m['text'] as String;
      final gpcs = ov?.gpcs ?? m['gpcs'] as String;
      Decomposition dec;
      try {
        dec = Decomposition.parse(gpcs, curriculum);
      } on FormatException catch (e) {
        anomalies.add(ContentAnomaly(id, e.message));
        dec = const Decomposition([]);
      }
      into[id] = ReadingItem(
        id: id,
        text: text,
        kind: kind,
        gpcs: gpcs,
        decomposition: dec,
        picture: m['picture'] as String?,
        category: (m['category'] ?? '') as String,
        level: (m['level'] ?? 'GS') as String,
        ipa: m['ipa'] as String?,
        note: m['note'] as String?,
      );
    }
  }

  static const _sylVowels = ['a', 'i', 'o', 'u', 'é', 'ou', 'e'];
  static const _sylConsonants = [
    'l', 'r', 'f', 's', 'ch', 'v', 'j', 'm', 'n', 'p', 't', 'b', 'd', 'c', 'g', 'z'
  ];

  /// Syllabes CV générées (et VC simples), avec la même décomposition que les mots.
  void _buildSyllables() {
    for (final c in _sylConsonants) {
      for (final v in _sylVowels) {
        // c et g devant e, i, é sont doux : on évite ces syllabes ambiguës.
        if ((c == 'c' || c == 'g') && (v == 'e' || v == 'i' || v == 'é')) continue;
        final gpcs = '$c.$v';
        final dec = Decomposition.parse(gpcs, curriculum);
        final text = '$c$v';
        final id = 'syl_$text';
        final ov = overrides[id];
        _syllables[id] = ReadingItem(
          id: id,
          text: ov?.text ?? text,
          kind: ContentKind.syllable,
          gpcs: gpcs,
          decomposition: dec,
          category: 'syllabe',
        );
      }
    }
    for (final v in ['a', 'i', 'o', 'u', 'ou']) {
      for (final c in ['l', 'r', 'f', 's', 'p']) {
        final gpcs = '$v.$c';
        final text = '$v$c';
        final id = 'syl_$text';
        if (_syllables.containsKey(id)) continue;
        _syllables[id] = ReadingItem(
          id: id,
          text: text,
          kind: ContentKind.syllable,
          gpcs: gpcs,
          decomposition: Decomposition.parse(gpcs, curriculum),
          category: 'syllabe',
        );
      }
    }
  }

  void _runChecks() {
    final lex = <String>{};
    for (final w in _words.values) {
      if (!lex.add(w.text.toLowerCase())) {
        anomalies.add(ContentAnomaly(w.id, 'Mot en double : « ${w.text} »'));
      }
    }
    for (final item in [..._words.values, ..._pseudo.values, ..._syllables.values]) {
      final letters = item.decomposition.units.map((u) => u.letters).join();
      final expected = item.text.toLowerCase().replaceAll(RegExp(r"[ '\-]"), '');
      if (item.decomposition.units.isNotEmpty && letters != expected) {
        anomalies.add(ContentAnomaly(item.id, 'Décomposition « $letters » différente de l’orthographe « ${item.text} »'));
      }
      if (audioKeys != null && audioKeyOf != null && item.kind != ContentKind.pseudo) {
        if (!audioKeys!.contains(audioKeyOf!(item.text))) {
          anomalies.add(ContentAnomaly(item.id, 'Pas de fichier audio pré-enregistré (voix système utilisée)',
              blocking: false));
        }
      }
    }
    for (final p in _pseudo.values) {
      if (lex.contains(p.text.toLowerCase())) {
        anomalies.add(ContentAnomaly(p.id, 'Ce pseudo-mot existe comme mot réel'));
      }
      if (p.ipa == null || p.ipa!.isEmpty) {
        anomalies.add(ContentAnomaly(p.id, 'Transcription phonétique absente'));
      }
    }
    for (final s in _sentences.values) {
      for (final w in s.words) {
        if (!lex.contains(w.toLowerCase())) {
          anomalies.add(ContentAnomaly(s.id, 'Mot « $w » absent de la banque : déchiffrabilité inconnue',
              blocking: false));
        }
      }
      final q = s.question;
      if (q != null && (q.answer < 0 || q.answer >= q.choices.length)) {
        anomalies.add(ContentAnomaly(s.id, 'Réponse de la question hors des choix'));
      }
    }
    for (final st in _stories.values) {
      for (final q in st.questions) {
        if (q.answer < 0 || q.answer >= q.choices.length) {
          anomalies.add(ContentAnomaly(st.id, 'Question « ${q.prompt} » : réponse hors des choix'));
        }
      }
      if (st.events.length < 3) {
        anomalies.add(ContentAnomaly(st.id, 'Moins de 3 événements à remettre en ordre', blocking: false));
      }
    }
  }

  // ---- Accès ----
  Iterable<ReadingItem> get words => _words.values;
  Iterable<ReadingItem> get pseudoWords => _pseudo.values;
  Iterable<ReadingItem> get syllables => _syllables.values;
  Iterable<Sentence> get sentences => _sentences.values;
  Iterable<Story> get stories => _stories.values;

  ReadingItem? readingItem(String id) => _words[id] ?? _pseudo[id] ?? _syllables[id];
  Sentence? sentence(String id) => _sentences[id];
  Story? story(String id) => _stories[id];

  ReadingItem? wordByText(String text) {
    final t = text.toLowerCase();
    for (final w in _words.values) {
      if (w.text.toLowerCase() == t) return w;
    }
    return null;
  }

  late final Map<String, ReadingItem> _lexicon = {
    for (final w in _words.values) w.text.toLowerCase(): w,
  };
  ReadingItem? lookup(String text) => _lexicon[text.toLowerCase()];

  List<ContentAnomaly> anomaliesFor(String id) => [for (final a in anomalies) if (a.itemId == id) a];

  /// Statut effectif : surcharge parent > anomalie bloquante > contrôle auto.
  ContentStatus statusOf(String id) {
    final ov = overrides[id]?.status;
    if (ov != null) return ov;
    if (anomalies.any((a) => a.itemId == id && a.blocking)) return ContentStatus.aVerifier;
    return ContentStatus.controleAuto;
  }

  /// Un item ne compte pour la maîtrise que s'il est validé par un humain.
  bool isEvaluative(String id) => statusOf(id) == ContentStatus.valide;

  /// Item jouable : tout sauf « à corriger » et sauf anomalies bloquantes.
  bool isPlayable(String id) {
    final s = statusOf(id);
    return s != ContentStatus.aCorriger && s != ContentStatus.aVerifier;
  }

  /// Phrase déchiffrable si tous ses mots sont dans la banque et déchiffrables.
  Set<String>? sentenceSkills(Sentence s) {
    final req = <String>{};
    for (final w in s.words) {
      final item = lookup(w);
      if (item == null) return null;
      req.addAll(item.requiredSkills);
    }
    return req;
  }

  List<ReviewEntry> reviewEntries() => [
        for (final w in _words.values)
          ReviewEntry(w.id, ContentKind.word, w.text,
              detail: '${w.decomposition.writtenSyllables.join(' - ')}   [${w.gpcs}]${w.note != null ? '  ${w.note}' : ''}',
              audioText: w.text),
        for (final p in _pseudo.values)
          ReviewEntry(p.id, ContentKind.pseudo, p.text,
              detail: '${p.decomposition.writtenSyllables.join(' - ')}   /${p.ipa}/', ipa: p.ipa),
        for (final s in _syllables.values)
          ReviewEntry(s.id, ContentKind.syllable, s.text, audioText: s.text),
        for (final s in _sentences.values)
          ReviewEntry(s.id, ContentKind.sentence, s.text,
              detail: s.question == null
                  ? null
                  : '${s.question!.prompt} → ${s.question!.choices[s.question!.answer]}',
              audioText: s.text),
        for (final st in _stories.values)
          ReviewEntry(st.id, ContentKind.story, st.title,
              detail: '${st.pages.length} pages, ${st.questions.length} questions, ${st.listenMode ? 'racontée' : 'à lire'}',
              audioText: st.pages.first.text),
      ];

  /// Réplique de Luna (sans variables substituées).
  List<String> lines(String context) => dialogues[context] ?? const [];
}
