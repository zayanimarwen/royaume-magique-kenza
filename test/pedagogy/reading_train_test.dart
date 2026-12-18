import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/adaptive_engine.dart';
import 'package:royaume_kenza/core/pedagogy/content_bank.dart';
import 'package:royaume_kenza/core/pedagogy/curriculum.dart';
import 'package:royaume_kenza/core/pedagogy/exercise.dart';
import 'package:royaume_kenza/core/pedagogy/generators/gen_context.dart';
import 'package:royaume_kenza/core/pedagogy/generators/reading_generators.dart';
import 'package:royaume_kenza/core/pedagogy/learner_model.dart';

dynamic _json(String f) => jsonDecode(File('assets/content/$f').readAsStringSync());

void main() {
  final curriculum = Curriculum.fromJson(_json('curriculum.json') as Map<String, dynamic>);
  final bank = ContentBank(
    curriculum: curriculum,
    wordsJson: [...(_json('words.json') as List), ...(_json('words_sentences.json') as List)],
    pseudoJson: _json('pseudowords.json') as List,
    sentencesJson: _json('sentences.json') as List,
    storiesJson: _json('stories.json') as List,
    dialoguesJson: _json('dialogues.json') as Map<String, dynamic>,
  );

  AdaptiveEngine engineWith(int introduced) {
    final model = LearnerModel();
    final e = AdaptiveEngine(
      curriculum: curriculum,
      bank: bank,
      model: model,
      config: EngineConfig(readingOrder: curriculum.defaultReadingOrder),
    )..updateIntroductions();
    model.introducedReadingCount = max(model.introducedReadingCount, introduced);
    return e;
  }

  List<String> texts(Exercise ex) => [for (final p in (ex as OrderExercise).pieces) p.text!];

  test('syllableTrain: profil neuf, le jeu reste ouvert', () {
    final engine = engineWith(0);
    final ctx = GenContext(bank: bank, engine: engine, rng: Random(1));
    final ex = syllableTrain(ctx, 'phono.fusion', 1);
    expect(texts(ex).length, greaterThanOrEqualTo(2));
  });

  test('syllableTrain: dès que possible, deux syllabes différentes et des items variés', () {
    // Avant 10 correspondances, « lili » est le seul mot de 2 syllabes lisible.
    for (final n in [10, 13, 16]) {
      final engine = engineWith(n);
      final recent = <String>{};
      final ids = <String>{};
      for (var i = 0; i < 12; i++) {
        final ctx = GenContext(bank: bank, engine: engine, rng: Random(i), recentItems: recent);
        final ex = syllableTrain(ctx, 'phono.fusion', 1 + i % 3);
        final t = texts(ex);

        expect(t.toSet().length, greaterThanOrEqualTo(2), reason: 'n=$n ${ex.itemId} $t');
        ids.add(ex.itemId!);
        recent.add(ex.itemId!);
      }
      expect(ids.length, greaterThanOrEqualTo(3), reason: 'n=$n');
    }
  });
}
