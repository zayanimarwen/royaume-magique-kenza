// Le statut de validation des contenus pilote bien la maîtrise (exigence parent).
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/content.dart';
import 'package:royaume_kenza/games/activities.dart';

import '../screens_child/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('réponse sur un mot non validé : enregistrée mais non évaluative', () async {
    final app = await makeApp();
    final run = app.startActivity(activityById('mots_magiques') ?? activities.first)!;
    final ex = run.exercises.firstWhere((e) => e.itemId != null);
    expect(app.bank.statusOf(ex.itemId!), isNot(ContentStatus.valide));
    app.recordAnswer(run: run, ex: ex, correct: true, attemptNumber: 1);
    expect(app.model.history.last.evaluative, isFalse);

    app.setContentStatus([ex.itemId!], ContentStatus.valide);
    expect(app.bank.isEvaluative(ex.itemId!), isTrue);
    app.recordAnswer(run: run, ex: ex, correct: true, attemptNumber: 1);
    expect(app.model.history.last.evaluative, isTrue);

    app.setContentStatus([ex.itemId!], ContentStatus.aCorriger);
    expect(app.bank.isPlayable(ex.itemId!), isFalse, reason: 'un contenu à corriger n’est plus proposé');
  });

  test('calcul généré (sans contenu à valider) : évaluatif', () async {
    final app = await makeApp();
    final run = app.startActivity(activityById('nombres_chateau')!)!;
    final ex = run.exercises.first;
    expect(ex.itemId, isNull);
    app.recordAnswer(run: run, ex: ex, correct: true, attemptNumber: 1);
    expect(app.model.history.last.evaluative, isTrue);
  });
}
