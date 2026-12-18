/// Générateurs d'exercices de lecture, phonologie et encodage.
///
/// Règles appliquées partout :
/// * en lecture autonome, le mot à décoder n'est jamais lu automatiquement
///   et aucune image n'accompagne le mot écrit ;
/// * seuls des mots déchiffrables avec les correspondances introduites sont
///   proposés à la lecture ;
/// * les distracteurs suivent les confusions observées et la difficulté.
library;

import '../content.dart';
import '../curriculum.dart';
import '../exercise.dart';
import 'gen_context.dart';

class GenerationException implements Exception {
  final String message;
  GenerationException(this.message);
  @override
  String toString() => message;
}

Choice _wordChoice(
  ReadingItem w, {
  bool correct = false,
  String? skill,
  bool showText = true,
  bool picture = false,
  String? speak,
}) => Choice(
  Face(text: showText ? w.text : null, picture: picture ? w.picture : null, speak: speak),
  correct: correct,
  skill: skill,
  itemId: w.id,
);

/// « Touche le son ou » : reconnaître le graphème d'un son entendu.
/// Mécaniques : pêche aux lettres, bulles magiques, coffres.
Exercise letterForSound(GenContext ctx, String skill, int difficulty) {
  final n = ctx.choicesFor(difficulty) + (difficulty >= 3 ? 1 : 0);
  final dis = ctx.distractorSkills(skill, n - 1, difficulty: difficulty);
  if (dis.isEmpty) throw GenerationException('Pas de distracteur pour $skill');
  final g = ctx.graphemeOf(skill);
  final choices = ctx.shuffled([
    Choice(Face(text: g), correct: true, skill: skill),
    for (final d in dis) Choice(Face(text: ctx.graphemeOf(d)), skill: d),
  ]);
  return ChoiceExercise(
    prompt: 'Écoute bien et touche ${ctx.soundPhrase(skill)}.',
    skills: [skill],
    choices: choices,
    mode: ReadingMode.listening,
    stimulusSpeak: phonemeSpeak(skill),
    hint:
        'Écoute encore : ${ctx.soundPhrase(skill)}, comme dans ${ctx.curriculum.skill(skill).examples.firstOrNull ?? ''}.',
    correction: 'Le son $g s’écrit ainsi : $g.',
  );
}

/// « Quel mot contient le son ou ? » — discrimination auditive.
/// Les mots sont prononcés (son étiré) quand on les touche ; images visibles.
Exercise wordWithSound(GenContext ctx, String skill, int difficulty, {bool multiple = false}) {
  final targets = ctx.anyWords(needPicture: true, containing: skill);
  if (targets.isEmpty) throw GenerationException('Aucun mot illustré avec $skill');
  final nChoices = ctx.choicesFor(difficulty);
  final disSkills = ctx.distractorSkills(skill, 3, difficulty: difficulty, onlyKnown: false);
  final skillIpa = ctx.curriculum.skill(skill).ipa;
  bool hasSound(ReadingItem w) => w.decomposition.requiredSkills.any(
    (s) => s == skill || (skillIpa.isNotEmpty && ctx.curriculum.skills[s]?.ipa == skillIpa),
  );
  final distractorPool = <ReadingItem>[];
  for (final d in disSkills) {
    distractorPool.addAll(ctx.anyWords(needPicture: true, containing: d).where((w) => !hasSound(w)));
  }
  if (distractorPool.length < nChoices - 1) {
    distractorPool.addAll(ctx.anyWords(needPicture: true).where((w) => !hasSound(w)));
  }
  final nTargets = multiple ? 2 : 1;
  final t = ctx.pickFresh(targets, nTargets, (w) => w.id);
  final d = ctx.pickFresh(distractorPool.toSet().toList(), nChoices - 1 + (multiple ? 1 : 0), (w) => w.id);
  final dSkill = {
    for (final w in d) w.id: disSkills.firstWhere((s) => w.decomposition.requiredSkills.contains(s), orElse: () => ''),
  };
  final choices = ctx.shuffled([
    for (final w in t)
      _wordChoice(w, correct: true, skill: skill, showText: false, picture: true, speak: emphasisSpeak(skill, w.text)),
    for (final w in d)
      _wordChoice(
        w,
        skill: dSkill[w.id]!.isEmpty ? null : dSkill[w.id],
        showText: false,
        picture: true,
        speak: dSkill[w.id]!.isEmpty ? w.text : emphasisSpeak(dSkill[w.id]!, w.text),
      ),
  ]);
  return ChoiceExercise(
    prompt: multiple
        ? 'Trouve tous les mots où tu entends ${ctx.soundPhrase(skill)}.'
        : 'Écoute bien. Quel mot contient ${ctx.soundPhrase(skill)} ?',
    skills: [skill, 'phono.son_dans_mot'],
    choices: choices,
    multiple: multiple,
    mode: ReadingMode.listening,
    stimulusSpeak: phonemeSpeak(skill),
    hint: 'Touche chaque image pour écouter le mot. Cherche ${ctx.soundPhrase(skill)}.',
    correction: 'On entend ${ctx.soundPhrase(skill)} dans « ${t.first.text} ».',
  );
}

/// Lire un mot (sans image ni audio) et choisir l'image correspondante.
Exercise readWordPickPicture(GenContext ctx, String skill, int difficulty) {
  var pool = ctx.decodableWords(needPicture: true, containing: skill);
  if (pool.isEmpty) pool = ctx.decodableWords(needPicture: true);
  if (pool.isEmpty) throw GenerationException('Aucun mot déchiffrable illustré');
  final target = ctx.pickFresh(pool, 1, (w) => w.id).first;
  final n = ctx.choicesFor(difficulty);
  // Distracteurs : mots illustrés partageant des lettres (proches visuellement).
  final others = ctx
      .anyWords(needPicture: true)
      .where((w) => w.id != target.id && w.picture != target.picture)
      .toList();
  int similarity(ReadingItem w) {
    final a = target.decomposition.requiredSkills, b = w.decomposition.requiredSkills;
    return a.intersection(b).length * 2 - (w.text.length - target.text.length).abs();
  }

  others.sort((a, b) => similarity(b).compareTo(similarity(a)));
  final head = others.take(difficulty >= 2 ? 12 : 40).toList()..shuffle(ctx.rng);
  final choices = ctx.shuffled([
    _wordChoice(target, correct: true, skill: skill, showText: false, picture: true),
    for (final w in head.take(n - 1)) _wordChoice(w, showText: false, picture: true),
  ]);
  return ChoiceExercise(
    prompt: 'Lis le mot magique, puis touche la bonne image.',
    skills: [
      ...target.decomposition.requiredSkills.where((s) => s == skill),
      ...target.decomposition.structureSkills,
      if (!target.decomposition.requiredSkills.contains(skill)) skill,
    ],
    itemId: target.id,
    choices: choices,
    mode: ReadingMode.autonomous,
    stimulus: Face(text: target.text),
    hint: 'Lis une syllabe à la fois : ${target.decomposition.writtenSyllables.join(' – ')}.',
    correction: 'Ce mot se lit « ${target.text} ».',
  );
}

/// Lire un mot ou un pseudo-mot écrit et choisir sa prononciation parmi des
/// propositions audio (aucune image : mesure honnête du décodage).
Exercise readAndListen(GenContext ctx, String skill, int difficulty, {required bool pseudo}) {
  final pool = pseudo ? ctx.decodablePseudo(containing: skill) : ctx.decodableWords(containing: skill);
  final fallback = pseudo ? ctx.decodablePseudo() : ctx.decodableWords();
  final usable = pool.isNotEmpty ? pool : fallback;
  if (usable.length < 2) throw GenerationException('Pas assez d’items déchiffrables');
  final target = ctx.pickFresh(usable, 1, (w) => w.id).first;
  final n = ctx.choicesFor(difficulty);
  // Distracteurs : items de même longueur partageant le plus de compétences.
  final candidates = (pseudo ? ctx.bank.pseudoWords : ctx.bank.words)
      .where((w) => w.id != target.id && ctx.playable(w) && !w.isFunctionWord && (!pseudo || w.ipa != null))
      .toList();
  int score(ReadingItem w) {
    final a = target.decomposition.units.map((u) => u.token).toList();
    final b = w.decomposition.units.map((u) => u.token).toList();
    var same = 0;
    for (var i = 0; i < a.length && i < b.length; i++) {
      if (a[i] == b[i]) same++;
    }
    return same * 3 - (a.length - b.length).abs() * 2;
  }

  candidates.sort((a, b) => score(b).compareTo(score(a)));
  final head = candidates.take(difficulty >= 3 ? 6 : 15).toList()..shuffle(ctx.rng);
  String speakOf(ReadingItem w) => w.kind == ContentKind.pseudo ? pseudoSpeak(w) : w.text;
  final choices = ctx.shuffled([
    Choice(
      Face(speak: speakOf(target), prop: 'bell'),
      correct: true,
      skill: skill,
      itemId: target.id,
    ),
    for (final w in head.take(n - 1))
      Choice(
        Face(speak: speakOf(w), prop: 'bell'),
        itemId: w.id,
        skill: target.decomposition.requiredSkills.difference(w.decomposition.requiredSkills).isEmpty
            ? null
            : w.decomposition.requiredSkills.difference(target.decomposition.requiredSkills).firstOrNull,
      ),
  ]);
  return ChoiceExercise(
    prompt: pseudo
        ? 'Voici un mot magique du royaume. Lis-le, puis écoute les cloches et touche celle qui dit ce mot.'
        : 'Lis ce mot, puis touche la cloche qui le dit.',
    skills: [skill, ...target.decomposition.structureSkills],
    itemId: target.id,
    pseudo: pseudo,
    choices: choices,
    mode: ReadingMode.autonomous,
    stimulus: Face(text: target.text),
    hint: 'Découpe : ${target.decomposition.writtenSyllables.join(' – ')}.',
    correction: 'Regarde bien chaque lettre : ${target.decomposition.writtenSyllables.join(' – ')}.',
  );
}

/// Syllabe entendue -> la retrouver écrite.
Exercise syllableHeard(GenContext ctx, String skill, int difficulty) {
  var pool = ctx.decodableSyllables(containing: skill);
  if (pool.isEmpty) pool = ctx.decodableSyllables();
  if (pool.length < 2) throw GenerationException('Pas de syllabes');
  final target = ctx.pickFresh(pool, 1, (s) => s.id).first;
  final n = ctx.choicesFor(difficulty);
  final others = ctx.bank.syllables.where((s) => s.id != target.id && ctx.engine.decodable(s, ctx.known)).toList();
  int score(ReadingItem s) {
    final a = target.decomposition.units, b = s.decomposition.units;
    var same = 0;
    for (var i = 0; i < a.length && i < b.length; i++) {
      if (a[i].token == b[i].token) same++;
    }
    return same;
  }

  others.sort((a, b) => score(b).compareTo(score(a)));
  final head = others.take(difficulty >= 2 ? 6 : 14).toList()..shuffle(ctx.rng);
  return ChoiceExercise(
    prompt: 'Écoute la syllabe et touche-la.',
    skills: [skill, 'struct.cv', 'phono.fusion'],
    itemId: target.id,
    choices: ctx.shuffled([
      Choice(
        Face(text: target.text),
        correct: true,
        skill: skill,
        itemId: target.id,
      ),
      for (final s in head.take(n - 1))
        Choice(
          Face(text: s.text),
          itemId: s.id,
          skill: s.decomposition.requiredSkills.difference(target.decomposition.requiredSkills).firstOrNull,
        ),
    ]),
    mode: ReadingMode.listening,
    stimulusSpeak: target.text,
    hint: 'Écoute le premier son, puis le deuxième.',
    correction: 'On entendait « ${target.text} ».',
  );
}

/// Train des syllabes : remettre les syllabes d'un mot dans l'ordre.
Exercise syllableTrain(GenContext ctx, String skill, int difficulty) {
  // Au moins deux syllabes différentes : « li – li » n'a pas d'ordre à
  // trouver.
  bool orderable(ReadingItem w) {
    final syl = w.decomposition.writtenSyllables;
    return syl.length >= 2 && syl.toSet().length >= 2;
  }

  var pool = ctx.decodableWords(containing: skill).where(orderable).toList();
  if (pool.length < 3) pool = ctx.decodableWords().where(orderable).toList();
  // Peu de vrais mots au début : on complète avec des mots inventés
  // déchiffrables (fusion syllabique pure), pour ne pas rejouer le même mot.
  if (pool.length < 3) {
    pool = [...pool, ...ctx.decodablePseudo().where((p) => p.ipa != null && orderable(p))];
  }
  // Tout premier jour (seul « lili » est déchiffrable) : on le garde plutôt
  // que de fermer le jeu.
  if (pool.isEmpty) pool = ctx.decodableWords().where((w) => w.decomposition.syllables.length >= 2).toList();
  if (pool.isEmpty) throw GenerationException('Pas de mot de 2 syllabes déchiffrable');
  final w = ctx.pickFresh(pool, 1, (x) => x.id).first;
  final pseudo = w.kind == ContentKind.pseudo;
  final syl = w.decomposition.writtenSyllables;
  final distract = difficulty >= 3
      ? [ctx.pickOne(ctx.decodableSyllables().where((s) => !syl.contains(s.text)).toList()).text]
      : <String>[];
  return OrderExercise(
    prompt: 'Écoute le mot et accroche les wagons dans l’ordre.',
    skills: [skill, 'phono.fusion', ...w.decomposition.structureSkills],
    itemId: w.id,
    pieces: [for (final s in syl) Face(text: s, speak: null)],
    distractors: [for (final s in distract) Face(text: s)],
    mode: ReadingMode.listening,
    stimulusSpeak: pseudo ? pseudoSpeak(w) : w.text,
    stimulus: w.picture != null ? Face(picture: w.picture) : null,
    hint: 'Le premier wagon est « ${syl.first} ».',
    correction: '${pseudo ? 'Le mot inventé' : 'Le mot'} « ${w.text} » se lit ${syl.join(' – ')}.',
  );
}

/// Le mot disparu / syllabe manquante : compléter un mot illustré.
Exercise missingSyllable(GenContext ctx, String skill, int difficulty) {
  final pool = ctx.decodableWords(needPicture: true).where((w) => w.decomposition.syllables.length >= 2).toList();
  if (pool.isEmpty) throw GenerationException('Pas de mot illustré de 2 syllabes');
  final withSkill = pool.where((w) => w.decomposition.requiredSkills.contains(skill)).toList();
  final w = ctx.pickFresh(withSkill.isNotEmpty ? withSkill : pool, 1, (x) => x.id).first;
  final syl = w.decomposition.writtenSyllables;
  var gap = ctx.rng.nextInt(syl.length);
  // Ne pas faire disparaître une syllabe purement muette.
  if (w.decomposition.syllables[gap].every((u) => u.type == UnitType.silent)) gap = 0;
  final missing = syl[gap];
  final n = ctx.choicesFor(difficulty);
  final distract =
      ctx.bank.syllables
          .where((s) => s.text != missing && ctx.engine.decodable(s, ctx.known))
          .map((s) => s.text)
          .toList()
        ..shuffle(ctx.rng);
  return ChoiceExercise(
    prompt: 'Il manque un morceau au mot. Touche la syllabe qui manque.',
    skills: ['write.syllabe_manquante', skill],
    itemId: w.id,
    choices: ctx.shuffled([
      Choice(Face(text: missing), correct: true, skill: skill),
      for (final s in distract.take(n - 1)) Choice(Face(text: s)),
    ]),
    mode: ReadingMode.guided,
    stimulus: Face(
      picture: w.picture,
      text: [for (var i = 0; i < syl.length; i++) i == gap ? '__' : syl[i]].join(),
      speak: w.text,
    ),
    stimulusSpeak: w.text,
    hint: 'Écoute le mot : « ${w.text} ».',
    correction: 'Il manquait « $missing » : ${syl.join(' – ')}.',
  );
}

/// Dictée / lettres mobiles : construire un mot ou une syllabe entendus.
Exercise dictation(GenContext ctx, String skill, int difficulty, {required bool syllable, bool showModel = false}) {
  final pool = syllable
      ? ctx.decodableSyllables(containing: skill)
      : ctx.decodableWords(containing: skill).where((w) => w.decomposition.units.length <= 7).toList();
  final fallback = syllable
      ? ctx.decodableSyllables()
      : ctx.decodableWords().where((w) => w.decomposition.units.length <= 7).toList();
  final usable = pool.isNotEmpty ? pool : fallback;
  if (usable.isEmpty) throw GenerationException('Rien à dicter');
  final w = ctx.pickFresh(usable, 1, (x) => x.id).first;
  // Les pièces sont les graphèmes (une pièce « ou », « ch »…) y compris muets.
  final pieces = [for (final u in w.decomposition.units) Face(text: u.letters)];
  final dis = <Face>[];
  final nDis = difficulty == 1 ? 1 : (difficulty == 2 ? 2 : 3);
  for (final ds in ctx.distractorSkills(skill, nDis, difficulty: difficulty)) {
    dis.add(Face(text: ctx.graphemeOf(ds)));
  }
  return OrderExercise(
    prompt: syllable
        ? 'Écoute la syllabe et écris-la avec les lettres magiques.'
        : 'Écoute le mot et écris-le avec les lettres magiques.',
    skills: [syllable ? 'write.encode_syllabe' : 'write.encode_mot', skill],
    itemId: w.id,
    pieces: pieces,
    distractors: dis,
    showModel: showModel,
    mode: ReadingMode.listening,
    stimulusSpeak: w.text,
    stimulus: !syllable && w.picture != null && difficulty == 1 ? Face(picture: w.picture) : null,
    hint: 'Écoute le premier son : ${ctx.graphemeOf(w.decomposition.units.first.skill)}.',
    correction: '« ${w.text} » s’écrit ${w.decomposition.units.map((u) => u.letters).join(' ')}.',
  );
}

/// Forêt des rimes : quel mot finit pareil ?
Exercise rhyme(GenContext ctx, String skill, int difficulty) {
  String? rimeOf(ReadingItem w) {
    final spoken = w.decomposition.units.where((u) => u.type != UnitType.silent).toList();
    final lastV = spoken.lastIndexWhere((u) => u.type == UnitType.vowel);
    if (lastV < 0) return null;
    final ipa = spoken.sublist(lastV).map((u) => ctx.curriculum.skills[u.skill]?.ipa ?? u.letters).join();
    return ipa;
  }

  final words = ctx.anyWords(needPicture: true);
  final byRime = <String, List<ReadingItem>>{};
  for (final w in words) {
    final r = rimeOf(w);
    if (r != null) byRime.putIfAbsent(r, () => []).add(w);
  }
  final rimes = byRime.entries.where((e) => e.value.length >= 2).toList();
  if (rimes.length < 3) throw GenerationException('Pas assez de rimes');
  final e = ctx.pickOne(rimes);
  final pair = ctx.shuffled(e.value).take(2).toList();
  final n = ctx.choicesFor(difficulty);
  final others = ctx.shuffled(rimes.where((x) => x.key != e.key).expand((x) => x.value)).take(n - 1).toList();
  return ChoiceExercise(
    prompt: 'Quel mot rime avec « ${pair[0].text} » ? Écoute bien la fin des mots.',
    skills: ['phono.rimes'],
    itemId: pair[0].id,
    choices: ctx.shuffled([
      _wordChoice(pair[1], correct: true, showText: false, picture: true, speak: pair[1].text),
      for (final w in others) _wordChoice(w, showText: false, picture: true, speak: w.text),
    ]),
    mode: ReadingMode.listening,
    stimulus: Face(picture: pair[0].picture, speak: pair[0].text),
    stimulusSpeak: pair[0].text,
    hint: 'Écoute la fin : « ${pair[0].text} »…',
    correction: '« ${pair[0].text} » et « ${pair[1].text} » finissent pareil.',
  );
}

/// Nombre de syllabes orales d'un mot illustré.
int oralSyllables(ReadingItem w) =>
    w.decomposition.syllables.where((s) => s.any((u) => u.type == UnitType.vowel)).length;

Exercise syllableCount(GenContext ctx, int difficulty) {
  final pool = ctx.anyWords(needPicture: true).where((w) => oralSyllables(w) >= 1 && oralSyllables(w) <= 4).toList();
  final w = ctx.pickFresh(pool, 1, (x) => x.id).first;
  final k = oralSyllables(w);
  return ChoiceExercise(
    prompt: 'Combien de syllabes entends-tu dans ce mot ? Tape dans tes mains.',
    skills: ['phono.syllabes'],
    itemId: w.id,
    choices: [
      for (var i = 1; i <= 4; i++)
        Choice(
          Face(text: '$i', count: i, prop: 'star'),
          correct: i == k,
        ),
    ],
    mode: ReadingMode.listening,
    stimulus: Face(picture: w.picture, speak: w.text),
    stimulusSpeak: w.text,
    hint: 'Dis le mot doucement en tapant dans tes mains.',
    correction:
        '« ${w.text} » : ${w.decomposition.writtenSyllables.where((s) => s.isNotEmpty).join(' – ')}, $k syllabe${k > 1 ? 's' : ''}.',
  );
}

/// Premier son d'un mot (attaque).
Exercise firstSound(GenContext ctx, String skill, int difficulty) {
  final pool = ctx.anyWords(needPicture: true).where((w) {
    final first = w.decomposition.units.firstWhere(
      (u) => u.type != UnitType.silent,
      orElse: () => w.decomposition.units.first,
    );
    return first.skill == skill;
  }).toList();
  if (pool.isEmpty) throw GenerationException('Aucun mot commençant par $skill');
  final w = ctx.pickFresh(pool, 1, (x) => x.id).first;
  final n = ctx.choicesFor(difficulty);
  final dis = ctx.distractorSkills(skill, n - 1, difficulty: difficulty);
  return ChoiceExercise(
    prompt: 'Par quel son commence ce mot ?',
    skills: ['phono.attaque', skill],
    itemId: w.id,
    choices: ctx.shuffled([
      Choice(
        Face(text: ctx.graphemeOf(skill), speak: phonemeSpeak(skill)),
        correct: true,
        skill: skill,
      ),
      for (final d in dis)
        Choice(
          Face(text: ctx.graphemeOf(d), speak: phonemeSpeak(d)),
          skill: d,
        ),
    ]),
    mode: ReadingMode.listening,
    stimulus: Face(picture: w.picture, speak: emphasisSpeak(skill, w.text)),
    stimulusSpeak: emphasisSpeak(skill, w.text),
    hint: 'Écoute le tout début du mot.',
    correction: '« ${w.text} » commence par ${ctx.soundPhrase(skill)}.',
  );
}

/// Pareil ou différent ? (discrimination de syllabes proches).
Exercise sameOrDifferent(GenContext ctx, String skill, int difficulty) {
  final dis = ctx.distractorSkills(skill, 1, difficulty: 3, onlyKnown: false);
  if (dis.isEmpty) throw GenerationException('Pas de son proche');
  final vowel = ctx.pickOne(['a', 'i', 'o', 'u', 'é']);
  final skillUnit = ctx.graphemeOf(skill);
  final disUnit = ctx.graphemeOf(dis.first);
  final s1 = _syllableText(ctx, skillUnit, vowel);
  final s2raw = _syllableText(ctx, disUnit, vowel);
  final same = ctx.rng.nextBool();
  final s2 = same ? s1 : s2raw;
  return ChoiceExercise(
    prompt: 'Écoute bien les deux sons. Sont-ils pareils ou différents ?',
    skills: ['phono.discrimination', skill],
    choices: [
      Choice(
        const Face(text: 'Pareils', prop: 'heart'),
        correct: same,
      ),
      Choice(
        const Face(text: 'Différents', prop: 'star'),
        correct: !same,
        skill: same ? null : dis.first,
      ),
    ],
    mode: ReadingMode.listening,
    stimulusSpeak: '$s1… $s2',
    hint: 'Écoute encore : « $s1 »… « $s2 ».',
    correction: same ? 'C’était deux fois « $s1 ».' : '« $s1 » et « $s2 » sont différents.',
  );
}

String _syllableText(GenContext ctx, String unit, String vowel) {
  final isVowel = ctx.curriculum.units.values.any((u) => u.letters == unit && u.type == UnitType.vowel);
  if (isVowel) return 'l$unit';
  if ((unit == 'c' || unit == 'g') && (vowel == 'i' || vowel == 'é')) return '${unit}a';
  return '$unit$vowel';
}

/// Lecture de phrase + question (compréhension écrite).
Exercise readSentence(GenContext ctx, int difficulty) {
  final maxLevel = difficulty + 1;
  final usable = ctx.bank.sentences.where((s) {
    if (s.question == null || s.level > maxLevel || !ctx.bank.isPlayable(s.id)) return false;
    final req = ctx.bank.sentenceSkills(s);
    return req != null && req.every(ctx.known.contains);
  }).toList();
  final pool = usable.isNotEmpty
      ? usable
      : ctx.bank.sentences.where((s) => s.question != null && s.level <= 1).toList();
  if (pool.isEmpty) throw GenerationException('Aucune phrase');
  final s = ctx.pickFresh(pool, 1, (x) => x.id).first;
  final q = s.question!;
  return ChoiceExercise(
    prompt: 'Lis la phrase magique, puis réponds à la question : ${q.prompt}',
    skills: ['comp.phrase'],
    itemId: s.id,
    choices: [
      for (var i = 0; i < q.choices.length; i++)
        Choice(
          Face(text: q.choices[i], speak: q.choices[i]),
          correct: i == q.answer,
        ),
    ],
    mode: usable.isNotEmpty ? ReadingMode.autonomous : ReadingMode.guided,
    stimulus: Face(text: s.text),
    hint: 'Relis la phrase doucement, mot par mot.',
    correction: 'La phrase disait : « ${s.text} »',
  );
}

/// Puzzle des phrases : remettre les mots dans l'ordre (phrase lue par Luna).
Exercise sentencePuzzle(GenContext ctx, int difficulty) {
  final maxWords = difficulty == 1 ? 4 : (difficulty == 2 ? 5 : 7);
  final pool = ctx.bank.sentences.where((s) {
    if (!ctx.bank.isPlayable(s.id)) return false;
    final req = ctx.bank.sentenceSkills(s);
    return s.words.length <= maxWords && s.words.length >= 3 && req != null && req.every(ctx.known.contains);
  }).toList();
  final fallback = ctx.bank.sentences.where((s) => s.words.length <= maxWords && s.words.length >= 3).toList();
  final usable = pool.isNotEmpty ? pool : fallback;
  if (usable.isEmpty) throw GenerationException('Aucune phrase');
  final s = ctx.pickFresh(usable, 1, (x) => x.id).first;
  final tokens = s.text.replaceAll(RegExp(r'\s+([?!:;.,])'), r'$1').split(' ');
  return OrderExercise(
    prompt: 'Écoute la phrase et range les mots dans l’ordre.',
    skills: ['write.phrase', 'comp.phrase'],
    itemId: s.id,
    pieces: [for (final t in tokens) Face(text: t)],
    joiner: ' ',
    mode: ReadingMode.listening,
    stimulusSpeak: s.text,
    hint: 'La phrase commence par une majuscule : « ${tokens.first} ».',
    correction: 'La phrase est : « ${s.text} »',
  );
}

/// Labyrinthe des mots : avancer de case en case sur les mots contenant le son.
Exercise wordMaze(GenContext ctx, String skill, int difficulty) {
  const rows = 4, cols = 4;
  final good = ctx.shuffled(ctx.anyWords(containing: skill).where((w) => w.text.length <= 7));
  final bad = ctx.shuffled(
    ctx.anyWords(excluding: skill).where((w) {
      final ipa = ctx.curriculum.skill(skill).ipa;
      return w.text.length <= 7 && !w.decomposition.requiredSkills.any((s) => ctx.curriculum.skills[s]?.ipa == ipa);
    }),
  );
  if (good.length < 7 || bad.length < 9) throw GenerationException('Pas assez de mots pour le labyrinthe');
  // Chemin monotone de (0,0) à (3,3) : droite ou bas.
  final path = <int>[0];
  var r = 0, c = 0;
  while (r < rows - 1 || c < cols - 1) {
    if (r == rows - 1) {
      c++;
    } else if (c == cols - 1) {
      r++;
    } else if (ctx.rng.nextBool()) {
      c++;
    } else {
      r++;
    }
    path.add(r * cols + c);
  }
  final cells = <Face>[];
  var gi = 0, bi = 0;
  for (var i = 0; i < rows * cols; i++) {
    final w = path.contains(i) ? good[gi++] : bad[bi++];
    cells.add(Face(text: w.text, speak: w.text, picture: w.picture));
  }
  return MazeExercise(
    prompt:
        'Aide Luna à traverser le labyrinthe : marche seulement sur les mots où tu entends ${ctx.soundPhrase(skill)}.',
    skills: [skill, 'phono.son_dans_mot'],
    rows: rows,
    cols: cols,
    cells: cells,
    path: path,
    mode: ReadingMode.listening,
    stimulusSpeak: phonemeSpeak(skill),
    hint: 'Touche un mot pour l’écouter avant d’avancer.',
  );
}

/// Dragon des sons : trier les mots (avec / sans le son).
Exercise soundSort(GenContext ctx, String skill, int difficulty) {
  final ipa = ctx.curriculum.skill(skill).ipa;
  final dis = ctx.distractorSkills(skill, 1, difficulty: difficulty, onlyKnown: false);
  final yes = ctx.shuffled(ctx.anyWords(needPicture: true, containing: skill)).take(3).toList();
  bool soundsDifferent(ReadingItem w) =>
      !w.decomposition.requiredSkills.any((s) => ctx.curriculum.skills[s]?.ipa == ipa);
  var useDistractor = dis.isNotEmpty;
  var no = useDistractor
      ? ctx.shuffled(ctx.anyWords(needPicture: true, containing: dis.first).where(soundsDifferent)).take(3).toList()
      : <ReadingItem>[];
  if (no.length < 2) {
    // Trop peu de mots illustrés avec le son proche : n'importe quel autre son.
    useDistractor = false;
    no = ctx.shuffled(ctx.anyWords(needPicture: true, excluding: skill).where(soundsDifferent)).take(3).toList();
  }
  if (yes.length < 2 || no.length < 2) throw GenerationException('Pas assez de mots à trier');
  return SortExercise(
    prompt:
        'Le dragon ne mange que les mots où l’on entend ${ctx.soundPhrase(skill)}. Donne-lui les bons mots, et mets les autres dans le panier.',
    skills: [skill, 'phono.son_dans_mot'],
    bins: [
      Face(text: ctx.graphemeOf(skill), prop: 'dragon'),
      const Face(text: 'autre son', prop: 'basket'),
    ],
    items: ctx.shuffled([
      for (final w in yes) (Face(picture: w.picture, speak: emphasisSpeak(skill, w.text), text: w.text), 0),
      for (final w in no)
        (Face(picture: w.picture, speak: useDistractor ? emphasisSpeak(dis.first, w.text) : w.text, text: w.text), 1),
    ]),
    mode: ReadingMode.listening,
    stimulusSpeak: phonemeSpeak(skill),
    hint: 'Touche l’image pour écouter le mot.',
  );
}

/// Memory des mots : associer mot écrit et image.
Exercise wordMemory(GenContext ctx, String skill, int difficulty) {
  final nPairs = difficulty == 1 ? 3 : (difficulty == 2 ? 4 : 6);
  var pool = ctx.decodableWords(needPicture: true);
  if (pool.length < nPairs) pool = ctx.anyWords(needPicture: true);
  final ws = ctx.pickFresh(pool.where((w) => w.decomposition.requiredSkills.contains(skill)).toList(), 2, (w) => w.id);
  final rest = ctx.pickFresh(pool.where((w) => !ws.contains(w)).toList(), nPairs - ws.length, (w) => w.id);
  final all = [...ws, ...rest];
  final pics = <String>{};
  final uniq = [
    for (final w in all)
      if (pics.add(w.picture!)) w,
  ];
  return PairsExercise(
    prompt: 'Retourne les cartes et retrouve chaque mot avec son image.',
    skills: [skill, 'comp.phrase'],
    pairs: [for (final w in uniq) (Face(text: w.text), Face(picture: w.picture))],
    mode: ReadingMode.autonomous,
    hint: 'Lis le mot de la carte, puis cherche son image.',
  );
}

/// Memory sonore : associer deux cartes qui font le même son.
Exercise soundMemory(GenContext ctx, String skill, int difficulty) {
  final nPairs = difficulty == 1 ? 3 : (difficulty == 2 ? 4 : 5);
  final skills = [skill, ...ctx.distractorSkills(skill, nPairs - 1, difficulty: difficulty, onlyKnown: false)];
  final pairs = <(Face, Face)>[];
  for (final s in skills) {
    final ws = ctx.shuffled(ctx.anyWords(needPicture: true, containing: s)).take(2).toList();
    if (ws.length < 2) continue;
    pairs.add((
      Face(picture: ws[0].picture, speak: emphasisSpeak(s, ws[0].text)),
      Face(picture: ws[1].picture, speak: emphasisSpeak(s, ws[1].text)),
    ));
  }
  if (pairs.length < 2) throw GenerationException('Pas assez de paires sonores');
  return PairsExercise(
    prompt: 'Écoute les cartes et retrouve les deux mots qui ont le même son.',
    skills: [skill, 'phono.discrimination'],
    pairs: pairs,
    mode: ReadingMode.listening,
    hint: 'Écoute bien le son qui dure longtemps dans chaque mot.',
  );
}

/// Lecture à voix haute validée par le parent.
Exercise readAloud(GenContext ctx, String skill, int difficulty) {
  final pseudo = ctx.rng.nextDouble() < 0.4;
  final pool = pseudo ? ctx.decodablePseudo(containing: skill) : ctx.decodableWords(containing: skill);
  final usable = pool.isNotEmpty ? pool : ctx.decodableWords();
  final w = ctx.pickFresh(usable, 1, (x) => x.id).first;
  return ChoiceExercise(
    prompt: 'Lis ce mot à voix haute. Un grand vérifie ta lecture.',
    skills: [skill, ...w.decomposition.structureSkills],
    itemId: w.id,
    pseudo: w.kind == ContentKind.pseudo,
    choices: const [
      Choice(Face(text: 'Bien lu', prop: 'star'), correct: true),
      Choice(Face(text: 'À retravailler', prop: 'heart')),
    ],
    mode: ReadingMode.autonomous,
    stimulus: Face(text: w.text),
    hint: 'Découpe : ${w.decomposition.writtenSyllables.join(' – ')}.',
  );
}

/// Compétences de lecture compatibles avec un générateur (sans planter).
bool canGenerate(Exercise Function() f) {
  try {
    f();
    return true;
  } catch (_) {
    return false;
  }
}
