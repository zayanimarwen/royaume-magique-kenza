/// Exports : CSV (historique, compétences), bilan PDF, fiches imprimables.
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/providers.dart';
import '../../../core/pedagogy/curriculum.dart';
import '../../../features/reports/csv_export.dart';
import '../../../features/reports/pdf_report.dart';
import '../../../features/reports/progress_summary.dart';
import '../../../games/activities.dart';
import '../parents_common.dart';

Future<ReportFonts> loadReportFonts() async => ReportFonts.fromBytes(
  regular: await rootBundle.load('assets/fonts/Andika-Regular.ttf'),
  bold: await rootBundle.load('assets/fonts/Andika-Bold.ttf'),
  cursive: await rootBundle.load('assets/fonts/PlaywriteFRModerne.ttf'),
);

/// Lettres (graphèmes) déjà introduites, dans l'ordre de lecture.
List<String> introducedLetters(AppController app) {
  final intro = app.engine.introducedReading();
  final out = <String>[];
  for (final id in app.engine.readingOrder) {
    final sk = app.curriculum.skills[id];
    if (sk == null || sk.kind != SkillKind.gpc || !intro.contains(id)) continue;
    final l = sk.shortLabel;
    if (l.isNotEmpty && !out.contains(l)) out.add(l);
  }
  return out;
}

/// Mots et pseudo-mots déchiffrables avec les sons introduits.
(List<String>, List<String>) decodableWords(AppController app, {int words = 24, int pseudo = 12}) {
  final known = app.engine.knownForDecoding();
  final w = [
    for (final i in app.bank.words)
      if (app.bank.isPlayable(i.id) && app.engine.decodable(i, known) && !i.text.contains(' ')) i.text,
  ]..sort((a, b) => a.length.compareTo(b.length));
  final p = [
    for (final i in app.bank.pseudoWords)
      if (app.bank.isPlayable(i.id) && app.engine.decodable(i, known)) i.text,
  ]..sort((a, b) => a.length.compareTo(b.length));
  List<String> spread(List<String> l, int n) {
    if (l.length <= n) return l;
    final step = l.length / n;
    return [for (var k = 0; k < n; k++) l[(k * step).floor()]];
  }

  return (spread(w.toSet().toList(), words), spread(p.toSet().toList(), pseudo));
}

class ExportsSection extends ConsumerStatefulWidget {
  const ExportsSection({super.key});
  @override
  ConsumerState<ExportsSection> createState() => _ExportsSectionState();
}

class _ExportsSectionState extends ConsumerState<ExportsSection> {
  String? _busy;

  String get _stamp {
    final n = DateTime.now();
    return '${n.year}${n.month.toString().padLeft(2, '0')}${n.day.toString().padLeft(2, '0')}';
  }

  Future<void> _run(String id, Future<(Uint8List, String, String)?> Function() build) async {
    if (_busy != null) return;
    setState(() => _busy = id);
    try {
      final r = await build();
      if (r != null && mounted) await shareFile(context, r.$1, r.$2, r.$3);
    } catch (e) {
      if (mounted) showSnack(context, 'Export impossible : $e');
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final name = app.profile.childName;
    final letters = introducedLetters(app);
    final (words, pseudo) = decodableWords(app);

    Widget action(
      String id,
      IconData icon,
      String title,
      String subtitle,
      Future<(Uint8List, String, String)?> Function() f,
    ) => Card(
      child: ListTile(
        key: ValueKey('export_$id'),
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: _busy == id
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.ios_share),
        onTap: _busy == null ? () => _run(id, f) : null,
      ),
    );

    return SectionPage(
      children: [
        const InfoBanner(
          'Les fichiers sont créés sur l’appareil puis partagés (ou téléchargés sur le web). '
          'Rien n’est envoyé automatiquement.',
        ),
        const SectionTitle('Tableurs (CSV)'),
        action(
          'csv_history',
          Icons.table_chart_outlined,
          'Historique des réponses',
          app.model.history.isEmpty
              ? 'Pas encore de données.'
              : '${app.model.history.length} réponse(s) — séparateur « ; », compatible Excel',
          () async {
            if (app.model.history.isEmpty) {
              showSnack(context, 'Pas encore de données à exporter.');
              return null;
            }
            final csv = attemptsCsv(
              app.model.history,
              app.curriculum,
              activityTitle: activityTitle,
              activityDomain: (id) {
                final d = activityById(id)?.domain;
                return d == null ? '' : domainLabels[d]!;
              },
              itemText: (id) =>
                  app.bank.readingItem(id)?.text ?? app.bank.sentence(id)?.text ?? app.bank.story(id)?.title,
            );
            return (csvBytes(csv), 'historique_${name}_$_stamp.csv', 'text/csv');
          },
        ),
        action(
          'csv_skills',
          Icons.grid_on,
          'État des compétences',
          '${app.curriculum.skills.length} compétences — statut, entraînement, preuves',
          () async {
            return (csvBytes(skillsCsv(app.model, app.curriculum)), 'competences_${name}_$_stamp.csv', 'text/csv');
          },
        ),
        const SectionTitle('Bilan PDF'),
        action(
          'pdf_report',
          Icons.picture_as_pdf_outlined,
          'Bilan de progrès',
          'Résumé, tableau par domaine, compétences, confusions, temps de jeu, recommandations',
          () async {
            final fonts = await loadReportFonts();
            final bytes = await buildProgressReportPdf(
              summary: ProgressSummary(app.curriculum, app.model),
              childName: name,
              recommendations: app.engine.recommendations(),
              fonts: fonts,
            );
            return (bytes, 'bilan_${name}_$_stamp.pdf', 'application/pdf');
          },
        ),
        const SectionTitle('Fiches imprimables'),
        action(
          'pdf_tracing',
          Icons.draw_outlined,
          'Fiche de tracé des lettres',
          letters.isEmpty
              ? 'Pas encore de lettres introduites.'
              : 'Lettres découvertes (script et cursive) : ${letters.join(', ')}',
          () async {
            if (letters.isEmpty) {
              showSnack(context, 'Pas encore de lettres introduites.');
              return null;
            }
            final bytes = await buildTracingWorksheetPdf(
              letters: letters,
              childName: name,
              fonts: await loadReportFonts(),
            );
            return (bytes, 'fiche_trace_${name}_$_stamp.pdf', 'application/pdf');
          },
        ),
        action(
          'pdf_reading',
          Icons.menu_book_outlined,
          'Fiche de lecture',
          words.isEmpty && pseudo.isEmpty
              ? 'Pas encore de mots déchiffrables avec les sons découverts.'
              : '${words.length} mot(s) et ${pseudo.length} pseudo-mot(s) déchiffrables avec les sons découverts',
          () async {
            if (words.isEmpty && pseudo.isEmpty) {
              showSnack(context, 'Pas encore de mots déchiffrables.');
              return null;
            }
            final bytes = await buildReadingWorksheetPdf(
              words: words,
              pseudoWords: pseudo,
              childName: name,
              fonts: await loadReportFonts(),
            );
            return (bytes, 'fiche_lecture_${name}_$_stamp.pdf', 'application/pdf');
          },
        ),
      ],
    );
  }
}
