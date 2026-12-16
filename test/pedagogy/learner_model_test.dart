// Règles de maîtrise, révisions espacées, confusions, persistance.
import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/learner_model.dart';

Attempt at(int session, {
  String skill = 'gpc.ou',
  String mechanic = 'choice',
  bool correct = true,
  bool firstTry = true,
  int hints = 0,
  bool assisted = false,
  bool evaluative = true,
  bool pseudo = false,
  bool speechUncertain = false,
  String? confusedWith,
}) =>
    Attempt(
      at: DateTime(2027, 1, 1).add(Duration(minutes: session * 60)),
      session: session,
      activityId: 'a',
      mechanic: mechanic,
      skills: [skill],
      correct: correct,
      firstTry: firstTry,
      hints: hints,
      assisted: assisted,
      evaluative: evaluative,
      pseudo: pseudo,
      speechUncertain: speechUncertain,
      confusedWith: confusedWith,
    );

void main() {
  const rules = MasteryRules();

  test('contenus non validés : jamais de maîtrise, même avec 50 réussites', () {
    final m = LearnerModel();
    for (var i = 0; i < 50; i++) {
      m.record(at(1 + i % 5, mechanic: i.isEven ? 'choice' : 'sort', evaluative: false, pseudo: true));
    }
    final s = m.state('gpc.ou');
    expect(s.practiced(rules), isTrue, reason: 'l’entraînement progresse quand même');
    expect(s.mastered(rules, isReading: true), isFalse);
    expect(s.evidence, isEmpty);
  });

  test('maîtrise : 4 preuves validées, 2 mécaniques, 2 séances, un pseudo-mot', () {
    final m = LearnerModel();
    m.record(at(1, mechanic: 'choice'));
    m.record(at(1, mechanic: 'choice'));
    m.record(at(2, mechanic: 'sort'));
    expect(m.state('gpc.ou').mastered(rules, isReading: true), isFalse, reason: '3 preuves seulement');
    m.record(at(2, mechanic: 'sort'));
    expect(m.state('gpc.ou').mastered(rules, isReading: true), isFalse, reason: 'pas de pseudo-mot');
    expect(m.state('gpc.ou').mastered(rules, isReading: false), isTrue);
    m.record(at(3, mechanic: 'order', pseudo: true));
    expect(m.state('gpc.ou').mastered(rules, isReading: true), isTrue);
  });

  test('une seule mécanique ou une seule séance ne suffit pas', () {
    final one = LearnerModel();
    for (var s = 1; s <= 4; s++) {
      one.record(at(s, mechanic: 'choice', pseudo: true));
    }
    expect(one.state('gpc.ou').mastered(rules, isReading: true), isFalse);
    final oneSession = LearnerModel();
    for (var i = 0; i < 6; i++) {
      oneSession.record(at(1, mechanic: i.isEven ? 'choice' : 'sort', pseudo: true));
    }
    expect(oneSession.state('gpc.ou').mastered(rules, isReading: true), isFalse);
  });

  test('aide, indice ou second essai : pas une preuve de maîtrise', () {
    final m = LearnerModel();
    m.record(at(1, hints: 1));
    m.record(at(1, assisted: true));
    m.record(at(2, firstTry: false));
    expect(m.state('gpc.ou').evidence, isEmpty);
  });

  test('reconnaissance vocale incertaine : ignorée, jamais une erreur', () {
    final m = LearnerModel();
    m.record(at(1, correct: false, speechUncertain: true));
    final s = m.state('gpc.ou');
    expect(s.attempts, 0);
    expect(s.recent, isEmpty);
  });

  test('révisions espacées comptées en séances [1, 2, 4…]', () {
    final m = LearnerModel();
    for (var i = 0; i < rules.minPracticeAttempts; i++) {
      m.record(at(1));
    }
    final s = m.state('gpc.ou');
    expect(s.reviewStage, 1);
    expect(s.nextReviewSession, 2);
    expect(s.reviewDue(1), isFalse);
    expect(s.reviewDue(2), isTrue);
    m.record(at(2)); // révision réussie
    expect(s.reviewStage, 2);
    expect(s.nextReviewSession, 2 + 2);
    m.record(at(4, correct: false)); // révision ratée : on recule d'un cran
    expect(s.reviewStage, 1);
    expect(s.nextReviewSession, 5);
  });

  test('confusions : par compétence et par paire', () {
    final m = LearnerModel();
    m.record(at(1, skill: 'gpc.b', correct: false, confusedWith: 'gpc.d'));
    m.record(at(1, skill: 'gpc.d', correct: false, confusedWith: 'gpc.b'));
    expect(m.state('gpc.b').confusions['gpc.d'], 1);
    expect(m.pairConfusions['gpc.b|gpc.d'], 2);
  });

  test('difficulté détectée sur la précision récente', () {
    final m = LearnerModel();
    for (var i = 0; i < 6; i++) {
      m.record(at(1, correct: i == 0));
    }
    expect(m.state('gpc.ou').struggling(), isTrue);
  });

  test('sauvegarde : aller-retour JSON sans perte', () {
    final m = LearnerModel();
    m.startSession(DateTime(2027, 1, 1));
    m.record(at(1, mechanic: 'choice', pseudo: true));
    m.record(at(1, skill: 'gpc.b', correct: false, confusedWith: 'gpc.d'));
    m.state('gpc.a').parentMarkedKnown = true;
    final back = LearnerModel.fromJson(m.toJson());
    expect(back.history.length, 2);
    expect(back.state('gpc.ou').evidence.length, 1);
    expect(back.state('gpc.ou').evidence.first.pseudo, isTrue);
    expect(back.state('gpc.a').parentMarkedKnown, isTrue);
    expect(back.pairConfusions, m.pairConfusions);
    expect(back.sessions.length, 1);
  });
}
