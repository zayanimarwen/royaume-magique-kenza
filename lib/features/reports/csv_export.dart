/// Exports CSV (Dart pur) : historique des réponses et état des compétences.
///
/// Format pensé pour Excel en français : séparateur point-virgule, UTF-8 avec
/// BOM, champs entre guillemets quand ils contiennent ; " ou un retour ligne.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../core/pedagogy/curriculum.dart';
import '../../core/pedagogy/learner_model.dart';
import 'progress_summary.dart';

const csvSeparator = ';';
const utf8Bom = [0xEF, 0xBB, 0xBF];

/// Échappe un champ CSV (RFC 4180, séparateur « ; »).
String csvField(Object? value) {
  final s = value?.toString() ?? '';
  if (s.contains(csvSeparator) || s.contains('"') || s.contains('\n') || s.contains('\r')) {
    return '"${s.replaceAll('"', '""')}"';
  }
  return s;
}

String csvLine(List<Object?> fields) => fields.map(csvField).join(csvSeparator);

/// Construit un document CSV (lignes séparées par CRLF).
String buildCsv(List<String> header, Iterable<List<Object?>> rows) {
  final b = StringBuffer()..write(csvLine(header));
  for (final r in rows) {
    b
      ..write('\r\n')
      ..write(csvLine(r));
  }
  b.write('\r\n');
  return b.toString();
}

/// Encode en UTF-8 précédé du BOM (Excel FR reconnaît alors les accents).
Uint8List csvBytes(String csv) => Uint8List.fromList([...utf8Bom, ...utf8.encode(csv)]);

String _yesNo(bool b) => b ? 'oui' : 'non';

const attemptsHeader = [
  'Date',
  'Heure',
  'Séance',
  'Activité',
  'Domaine',
  'Compétences',
  'Contenu',
  'Réponse correcte',
  'Premier essai',
  'Indices',
  'Aide',
  'Réussite autonome',
  'Contenu validé (compte pour la maîtrise)',
  'Pseudo-mot',
  'Validé par un adulte (lecture à voix haute)',
  'Reconnaissance vocale incertaine',
  'Confondu avec',
];

/// Historique des réponses, du plus ancien au plus récent.
///
/// [activityTitle] / [activityDomain] / [itemText] : résolutions facultatives
/// (titre d'activité, domaine, texte du contenu) fournies par l'application.
String attemptsCsv(
  List<Attempt> history,
  Curriculum curriculum, {
  String Function(String activityId)? activityTitle,
  String Function(String activityId)? activityDomain,
  String? Function(String itemId)? itemText,
}) {
  String label(String id) => curriculum.skills[id]?.label ?? id;
  return buildCsv(attemptsHeader, [
    for (final a in history)
      [
        formatDate(a.at),
        '${a.at.hour.toString().padLeft(2, '0')}:${a.at.minute.toString().padLeft(2, '0')}',
        a.session,
        activityTitle?.call(a.activityId) ?? a.activityId,
        activityDomain?.call(a.activityId) ?? '',
        a.skills.map(label).join(', '),
        a.itemId == null ? '' : (itemText?.call(a.itemId!) ?? a.itemId),
        _yesNo(a.correct),
        _yesNo(a.firstTry),
        a.hints,
        _yesNo(a.assisted),
        _yesNo(a.autonomousSuccess),
        _yesNo(a.evaluative),
        _yesNo(a.pseudo),
        _yesNo(a.parentValidated),
        _yesNo(a.speechUncertain),
        a.confusedWith == null ? '' : label(a.confusedWith!),
      ],
  ]);
}

const skillsHeader = [
  'Identifiant',
  'Compétence',
  'Domaine',
  'Niveau',
  'Statut (estimation interne)',
  'Entraînement (%)',
  'Réponses',
  'Réussites',
  'Réussites autonomes',
  'Réussites avec aide',
  'Preuves sur contenus validés',
  'Jeux différents (preuves)',
  'Séances différentes (preuves)',
  'Preuve sur pseudo-mot',
  'Déclarée connue par le parent',
];

/// État de toutes les compétences du référentiel (ordre du référentiel).
String skillsCsv(LearnerModel model, Curriculum curriculum) {
  final summary = ProgressSummary(curriculum, model);
  final skills = curriculum.skills.values.toList()
    ..sort((a, b) {
      final d = a.domain.index.compareTo(b.domain.index);
      return d != 0 ? d : a.defaultOrder.compareTo(b.defaultOrder);
    });
  return buildCsv(skillsHeader, [
    for (final sk in skills)
      () {
        final st = model.skills[sk.id];
        return [
          sk.id,
          sk.label,
          domainLabels[sk.domain],
          sk.level,
          summary.statusOf(sk).label,
          st == null || st.attempts == 0 ? '' : (st.practice * 100).round(),
          st?.attempts ?? 0,
          st?.successes ?? 0,
          st?.autonomousSuccesses ?? 0,
          st?.assistedSuccesses ?? 0,
          st?.evidence.length ?? 0,
          st == null ? 0 : st.evidence.map((e) => e.mechanic).toSet().length,
          st == null ? 0 : st.evidence.map((e) => e.session).toSet().length,
          _yesNo(st?.evidence.any((e) => e.pseudo) ?? false),
          _yesNo(st?.parentMarkedKnown ?? false),
        ];
      }(),
  ]);
}
