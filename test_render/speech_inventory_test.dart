// Inventaire de tout ce que Luna peut dire et qui n'est pas dans les contenus
// JSON (consignes, indices, corrections générés par les jeux, répliques à
// variables, événements de l'aventure…), pour l'enregistrer d'avance avec la
// voix de Luna (tools/audio/render_tts.py, fichier tools/audio/generated_speech.json).
//
//   flutter test test_render/speech_inventory_test.dart [--dart-define=SEEDS=40]
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/audio/speech_pieces.dart';
import 'package:royaume_kenza/core/dialogue/dialogue_engine.dart';
import 'package:royaume_kenza/core/pedagogy/adaptive_engine.dart';
import 'package:royaume_kenza/core/pedagogy/content_bank.dart';
import 'package:royaume_kenza/core/pedagogy/curriculum.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/core/pedagogy/generators/gen_context.dart';
import 'package:royaume_kenza/core/pedagogy/learner_model.dart';
import 'package:royaume_kenza/core/rewards/rewards.dart';
import 'package:royaume_kenza/core/story/story.dart';
import 'package:royaume_kenza/games/activities.dart';

dynamic _json(String f) => jsonDecode(File('assets/content/$f').readAsStringSync());

const _seeds = int.fromEnvironment('SEEDS', defaultValue: 40);

void main() {
  test('inventaire des phrases de Luna', () {
    final curriculum = Curriculum.fromJson(_json('curriculum.json') as Map<String, dynamic>);
    final dialogues = _json('dialogues.json') as Map<String, dynamic>;
    final bank = ContentBank(
      curriculum: curriculum,
      wordsJson: [...(_json('words.json') as List), ...(_json('words_sentences.json') as List)],
      pseudoJson: _json('pseudowords.json') as List,
      sentencesJson: _json('sentences.json') as List,
      storiesJson: _json('stories.json') as List,
      dialoguesJson: dialogues,
    );
    final engine = AdaptiveEngine(
      curriculum: curriculum,
      bank: bank,
      model: LearnerModel(),
      config: EngineConfig(readingOrder: curriculum.defaultReadingOrder),
    )..updateIntroductions();
    // Fin de parcours : tout est connu (les jeux tirent alors dans toute la banque).
    final fullModel = LearnerModel();
    for (final id in curriculum.skills.keys) {
      fullModel.state(id).parentMarkedKnown = true;
    }
    final fullEngine = AdaptiveEngine(
      curriculum: curriculum,
      bank: bank,
      model: fullModel,
      config: EngineConfig(readingOrder: curriculum.defaultReadingOrder),
    )..updateIntroductions();

    final texts = <String>{};
    void add(String? t) {
      if (t == null) return;
      final s = t.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (s.isEmpty || s.startsWith('§')) return;
      texts.add(s);
    }

    void face(Face? f) => add(f?.speak);

    // 1. Exercices générés.
    for (final def in activities) {
      add(def.intro);
      // Seulement les compétences que le moteur peut proposer pour ce jeu
      // (candidats quand tout est connu), au début et à la fin du parcours.
      final skills = {
        ...def.candidates(fullEngine, parentReadAloud: false),
        ...def.candidates(fullEngine, parentReadAloud: true),
      };
      for (final skill in skills) {
        for (var d = 1; d <= 3; d++) {
          for (var seed = 0; seed < _seeds; seed++) {
            Exercise ex;
            try {
              ex = def.generate(
                  GenContext(bank: bank, engine: seed < _seeds ~/ 2 ? engine : fullEngine, rng: Random(seed * 31 + d)),
                  skill,
                  d,
                  parentReadAloud: seed.isEven);
            } catch (_) {
              continue;
            }
            add(ex.prompt);
            add(ex.hint);
            add(ex.correction);
            add(ex.stimulusSpeak);
            face(ex.stimulus);
            switch (ex) {
              case ChoiceExercise(:final choices):
                for (final c in choices) {
                  face(c.face);
                }
              case OrderExercise(:final pieces, :final distractors):
                for (final f in [...pieces, ...distractors]) {
                  face(f);
                }
              case PairsExercise(:final pairs):
                for (final p in pairs) {
                  face(p.$1);
                  face(p.$2);
                }
              case SortExercise(:final bins, :final items):
                for (final f in bins) {
                  face(f);
                }
                for (final i in items) {
                  face(i.$1);
                }
              case MazeExercise(:final cells):
                for (final f in cells) {
                  face(f);
                }
              default:
            }
          }
        }
      }
    }

    // 2. Répliques à variables (le prénom est remplacé par l'application).
    final dlg = DialogueEngine({
      for (final e in dialogues.entries) e.key: [for (final l in e.value as List) '$l'],
    }, childName: 'Kenza', companionName: 'Luna');
    // Nouveaux sons annoncés par Luna (game_screen._intro) : compétences de lecture.
    final sounds = {for (final s in curriculum.skills.values) if (s.ipa.isNotEmpty) s.shortLabel};
    for (final e in dialogues.entries) {
      for (final raw in (e.value as List).map((l) => '$l')) {
        final vars = RegExp(r'\{(\w+)\}').allMatches(raw).map((m) => m.group(1)!).toSet()
          ..removeAll({'name', 'companion'});
        if (vars.isEmpty) continue;
        final values = <String, List<Object>>{
          for (final v in vars)
            v: switch (v) {
              'sound' => sounds.toList(),
              'world' => [for (final w in storyWorlds) w.name],
              _ => [for (var i = 1; i <= 10; i++) i],
            },
        };
        // Produit cartésien (au plus deux variables par réplique).
        var combos = <Map<String, Object>>[{}];
        values.forEach((k, vs) => combos = [
              for (final c in combos)
                for (final v in vs) {...c, k: v},
            ]);
        for (final c in combos) {
          add(dlg.fill(raw, c));
        }
      }
    }

    // 3. Aventure : événements, trophées, phrases fixes des jeux.
    for (final w in storyWorlds) {
      add('Voici une clé de cristal, offerte par ${w.guardian}.');
      add('Une clé de cristal ! ${w.guardian} te la donne avec un grand sourire.');
      add('Tu as gagné ${w.magicObject} !');
    }
    add('Le troisième fragment du sort ! Il brille de mille feux.');
    add('Tu as trouvé un fragment du sort magique !');
    for (final s in TowerStage.values) {
      add(towerStageLabel(s));
    }
    for (final t in trophies) {
      add('Nouveau trophée : ${t.label} !');
    }
    add('Regarde bien les lettres, on le relira ensemble plus tard.');
    add('Lis une syllabe à la fois, en suivant les couleurs.');
    add('Le micro n’est pas disponible. Tu peux toucher l’écran.');

    // 4. Morceaux pour assembler les phrases à guillemets, nombres ou syllabes.
    final full = <String>{};
    final pieces = <String>{};
    final quoted = <String>{};
    final spelled = <String>{};
    final numbers = <int>{for (var i = 0; i <= 100; i++) i};
    for (final t in texts) {
      if (isSpelledSpeech(t)) {
        spelled.add(t);
        continue;
      }
      final p = splitSpeech(t);
      // Phrase entière enregistrée sauf si elle contient des syllabes ou des
      // mots entre guillemets (toujours assemblés, voir speech_pieces.dart).
      if (!p.any((x) => x.kind == PieceKind.quoted || x.kind == PieceKind.spelled)) full.add(t);
      for (final x in p) {
        switch (x.kind) {
          case PieceKind.text:
            pieces.add(x.text);
          case PieceKind.number:
            numbers.add(int.parse(x.text));
          case PieceKind.quoted:
            quoted.add(x.text);
          case PieceKind.spelled:
            spelled.add(x.text);
        }
      }
    }
    final out = {
      'format': 'royaume-generated-speech/1',
      'notes': 'Généré par test_render/speech_inventory_test.dart (SEEDS=$_seeds). Ne pas modifier à la main.',
      'texts': full.toList()..sort(),
      'pieces': pieces.toList()..sort(),
      'numbers': numbers.toList()..sort(),
      // Entre guillemets (syllabes, mots) : clips existants du mot ou de la syllabe,
      // jamais rendus par Luna (Supertonic les lit mal). Pour contrôle seulement.
      'quoted': quoted.toList()..sort(),
      // Syllabes détachées, lettres épelées : voix de référence seulement.
      'spelled': spelled.toList()..sort(),
    };
    File('tools/audio/generated_speech.json').writeAsStringSync(const JsonEncoder.withIndent(' ').convert(out));
    // ignore: avoid_print
    print('textes ${texts.length}, entiers ${full.length}, morceaux ${pieces.length}, nombres ${numbers.length}');
  }, timeout: const Timeout(Duration(minutes: 30)));
}
