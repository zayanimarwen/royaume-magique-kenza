import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:royaume_kenza/core/pedagogy/curriculum.dart';
import 'package:royaume_kenza/core/pedagogy/learner_model.dart';
import 'package:royaume_kenza/features/reports/csv_export.dart';
import 'package:royaume_kenza/features/reports/pdf_report.dart';
import 'package:royaume_kenza/features/reports/progress_summary.dart';

Curriculum _curriculum() =>
    Curriculum.fromJson(jsonDecode(File('assets/content/curriculum.json').readAsStringSync()) as Map<String, dynamic>);

final _now = DateTime(2026, 3, 10, 10);

LearnerModel _model() {
  final m = LearnerModel();
  final now = _now;
  final s = m.startSession(now.subtract(const Duration(minutes: 12)));
  m.record(
    Attempt(
      at: now.subtract(const Duration(minutes: 10)),
      session: 1,
      activityId: 'peche_lettres',
      mechanic: 'choice',
      skills: const ['gpc.a'],
      itemId: 'w_ami',
      correct: true,
    ),
  );
  m.record(
    Attempt(
      at: now.subtract(const Duration(minutes: 9)),
      session: 1,
      activityId: 'peche_lettres',
      mechanic: 'choice',
      skills: const ['gpc.an'],
      correct: false,
      firstTry: true,
      confusedWith: 'gpc.on',
    ),
  );
  m.record(
    Attempt(
      at: now.subtract(const Duration(minutes: 8)),
      session: 1,
      activityId: 'peche_lettres',
      mechanic: 'choice',
      skills: const ['gpc.an'],
      correct: true,
      firstTry: false,
      hints: 1,
    ),
  );
  s.end = now;
  return m;
}

ReportFonts _fonts() {
  ByteData f(String p) => ByteData.sublistView(File(p).readAsBytesSync());
  return ReportFonts.fromBytes(
    regular: f('assets/fonts/Andika-Regular.ttf'),
    bold: f('assets/fonts/Andika-Bold.ttf'),
    cursive: f('assets/fonts/PlaywriteFRModerne.ttf'),
  );
}

void main() {
  group('CSV', () {
    test('échappement des champs', () {
      expect(csvField('simple'), 'simple');
      expect(csvField('a;b'), '"a;b"');
      expect(csvField('il dit "oui"'), '"il dit ""oui"""');
      expect(csvField('ligne\nsuivante'), '"ligne\nsuivante"');
      expect(csvField(null), '');
      expect(csvLine(['a', 1, 'b;c']), 'a;1;"b;c"');
    });

    test('BOM UTF-8 et accents', () {
      final b = csvBytes('Élève;été\r\n');
      expect(b.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      expect(utf8.decode(b.sublist(3)), 'Élève;été\r\n');
    });

    test('historique : en-tête et lignes', () {
      final c = _curriculum();
      final csv = attemptsCsv(
        _model().history,
        c,
        activityTitle: (id) => 'Titre; avec "guillemets"',
        itemText: (id) => id == 'w_ami' ? 'ami' : null,
      );
      final lines = csv.split('\r\n');
      expect(lines.first, attemptsHeader.join(';'));
      expect(lines.length, 1 + 3 + 1); // en-tête + 3 réponses + fin
      expect(lines[1], contains('"Titre; avec ""guillemets"""'));
      expect(lines[1], contains(';ami;'));
      expect(lines[2], contains(c.skills['gpc.on']!.label));
    });

    test('compétences : une ligne par compétence', () {
      final c = _curriculum();
      final csv = skillsCsv(_model(), c);
      final lines = csv.trim().split('\r\n');
      expect(lines.first, skillsHeader.join(';'));
      expect(lines.length, c.skills.length + 1);
      expect(lines.firstWhere((l) => l.startsWith('gpc.a;')), contains(';1;1;1;0;'));
    });
  });

  group('Synthèse', () {
    test('compte réel des réussites et du temps', () {
      final s = ProgressSummary(_curriculum(), _model(), now: _now);
      expect(s.hasData, isTrue);
      expect(s.totalAnswers, 3);
      expect(s.autonomousSuccesses, 1);
      expect(s.helpedSuccesses, 1);
      expect(s.notYet, 1);
      expect(s.playedToday.inMinutes, 12);
      expect(s.confusions().single.count, 1);
    });

    test('sans données', () {
      final s = ProgressSummary(_curriculum(), LearnerModel());
      expect(s.hasData, isFalse);
      expect(s.global[SkillStatus.nonDecouvert], s.global.total);
    });
  });

  group('PDF', () {
    test('bilan de progrès', () async {
      final bytes = await buildProgressReportPdf(
        summary: ProgressSummary(_curriculum(), _model()),
        childName: 'Kenza',
        recommendations: const ['Réviser « an » et « on ».'],
        fonts: _fonts(),
      );
      expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
    });

    test('bilan sans données', () async {
      final bytes = await buildProgressReportPdf(
        summary: ProgressSummary(_curriculum(), LearnerModel()),
        childName: 'Kenza',
        recommendations: const [],
        fonts: _fonts(),
      );
      expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
    });

    test('fiches de tracé et de lecture', () async {
      final f = _fonts();
      final trace = await buildTracingWorksheetPdf(letters: const ['a', 'é', 'ou', 'ch'], childName: 'Kenza', fonts: f);
      expect(String.fromCharCodes(trace.sublist(0, 4)), '%PDF');
      final read = await buildReadingWorksheetPdf(
        words: const ['ami', 'lola', 'été'],
        pseudoWords: const ['lifo'],
        childName: 'Kenza',
        fonts: f,
      );
      expect(String.fromCharCodes(read.sublist(0, 4)), '%PDF');
    });
  });
}
