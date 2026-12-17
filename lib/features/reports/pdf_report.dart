/// Documents PDF (Dart pur, package pdf) : bilan de progrès et fiches
/// imprimables (tracé de lettres, lecture de mots et pseudo-mots).
///
/// Les polices sont fournies par l'appelant (assets Andika / PlaywriteFR) pour
/// garantir les accents français. Aucune donnée n'est inventée : sans données
/// enregistrées, le bilan l'indique explicitement.
library;

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/pedagogy/curriculum.dart';
import '../../core/pedagogy/learner_model.dart';
import 'progress_summary.dart';

/// Polices utilisées dans les PDF.
class ReportFonts {
  final pw.Font regular;
  final pw.Font bold;
  final pw.Font cursive;
  const ReportFonts({required this.regular, required this.bold, required this.cursive});

  factory ReportFonts.fromBytes({required ByteData regular, required ByteData bold, required ByteData cursive}) =>
      ReportFonts(regular: pw.Font.ttf(regular), bold: pw.Font.ttf(bold), cursive: pw.Font.ttf(cursive));

  pw.ThemeData get theme => pw.ThemeData.withFont(base: regular, bold: bold);
}

const reportDisclaimer =
    'Ces résultats sont des estimations internes calculées par l’application à partir des '
    'réponses enregistrées sur cet appareil. Ce ne sont pas des évaluations scolaires officielles. Seuls les '
    'contenus validés manuellement par un adulte comptent pour la maîtrise.';

const _accent = PdfColor.fromInt(0xFF5B3C88);

pw.Widget _h(String t) => pw.Padding(
  padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
  child: pw.Text(
    t,
    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: _accent),
  ),
);

pw.Widget _p(String t, {double size = 10.5, PdfColor? color}) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 3),
  child: pw.Text(
    t,
    style: pw.TextStyle(fontSize: size, color: color),
  ),
);

pw.Widget _bullets(List<String> items, {String empty = 'Aucun.'}) => items.isEmpty
    ? _p(empty, color: PdfColors.grey700)
    : pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [for (final i in items) _p('•  $i')]);

/// Bilan de progrès imprimable.
Future<Uint8List> buildProgressReportPdf({
  required ProgressSummary summary,
  required String childName,
  required List<String> recommendations,
  required ReportFonts fonts,
  DateTime? date,
}) async {
  final doc = pw.Document(title: 'Bilan de progrès — $childName', author: 'Le Royaume Magique de Kenza');
  final now = date ?? DateTime.now();
  final g = summary.global;
  final hasData = summary.hasData;

  String skillLine(Skill s) {
    final st = summary.model.skills[s.id];
    final pct = st == null || st.attempts == 0 ? '' : ' — entraînement ${(st.practice * 100).round()} %';
    return '${s.label} (${domainLabels[s.domain]})$pct';
  }

  doc.addPage(
    pw.MultiPage(
      theme: fonts.theme,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      footer: (ctx) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Estimations internes — pas une évaluation officielle',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
          pw.Text(
            'Page ${ctx.pageNumber} / ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
      build: (ctx) => [
        pw.Text(
          'Bilan de progrès de $childName',
          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: _accent),
        ),
        _p('Le Royaume Magique de Kenza — édité le ${formatDateTime(now)}', color: PdfColors.grey700),
        pw.Container(
          margin: const pw.EdgeInsets.only(top: 8),
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            color: PdfColors.amber50,
            border: pw.Border.all(color: PdfColors.amber300),
          ),
          child: pw.Text(reportDisclaimer, style: const pw.TextStyle(fontSize: 9)),
        ),
        _h('Résumé'),
        if (!hasData)
          _p('Pas encore de données : aucune activité n’a encore été jouée sur cet appareil.')
        else ...[
          _p('Compétences du référentiel : ${g.total}. Rencontrées : ${g.started}.'),
          _p(
            'Acquises : ${g[SkillStatus.acquis]} — en cours : ${g[SkillStatus.enCours]} — '
            'à retravailler : ${g[SkillStatus.aRevoir]} — découverte : ${g[SkillStatus.decouverte]}.',
          ),
          _p(
            'Réponses enregistrées : ${summary.totalAnswers}. Réussites autonomes (premier essai, sans aide) : '
            '${summary.autonomousSuccesses}. Réussites avec aide ou après plusieurs essais : ${summary.helpedSuccesses}.',
          ),
        ],
        _h('Progrès par domaine'),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
          headers: [
            'Domaine',
            'Acquis',
            'En cours',
            'À retravailler',
            'Découverte',
            'Pas encore',
            'Entraînement moyen',
          ],
          data: [
            for (final d in Domain.values)
              () {
                final c = summary.byDomain[d]!;
                final avg = summary.averagePractice(d);
                return [
                  domainLabels[d]!,
                  '${c[SkillStatus.acquis]}',
                  '${c[SkillStatus.enCours]}',
                  '${c[SkillStatus.aRevoir]}',
                  '${c[SkillStatus.decouverte]}',
                  '${c[SkillStatus.nonDecouvert]}',
                  avg == null ? '—' : '${(avg * 100).round()} %',
                ];
              }(),
          ],
        ),
        _h('Compétences acquises'),
        _bullets([
          for (final s in summary.skillsWithStatus(SkillStatus.acquis)) skillLine(s),
        ], empty: 'Aucune compétence acquise pour l’instant (la maîtrise exige des contenus validés).'),
        _h('Compétences en cours d’acquisition'),
        _bullets([for (final s in summary.skillsWithStatus(SkillStatus.enCours)) skillLine(s)]),
        _h('À retravailler'),
        _bullets([for (final s in summary.skillsWithStatus(SkillStatus.aRevoir)) skillLine(s)]),
        _h('Confusions fréquentes'),
        _bullets([
          for (final c in summary.confusions(limit: 8)) '« ${c.labelA} » et « ${c.labelB} » : ${c.count} fois',
        ], empty: 'Aucune confusion enregistrée.'),
        _h('Temps de jeu'),
        if (summary.model.sessions.isEmpty)
          _p('Pas encore de données.')
        else ...[
          _p(
            'Aujourd’hui : ${formatDuration(summary.playedToday)} — 7 derniers jours : '
            '${formatDuration(summary.playedLast7Days)} — séances enregistrées : ${summary.model.sessions.length}.',
          ),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            headers: [for (final (d, _) in summary.last7Days) '${d.day}/${d.month}'],
            data: [
              [for (final (_, t) in summary.last7Days) formatDuration(t)],
            ],
          ),
        ],
        _h('Recommandations'),
        _bullets(recommendations, empty: 'Pas de recommandation particulière pour l’instant.'),
      ],
    ),
  );
  return doc.save();
}

/// Ligne de tracé : modèle plein puis copies en pointillés, avec lignes guides.
class _TraceLine extends pw.Widget {
  final String text;
  final pw.Font font;
  final double fontSize;
  static const double height = 58;
  _TraceLine(this.text, this.font, {this.fontSize = 34});

  @override
  void layout(pw.Context context, pw.BoxConstraints constraints, {bool parentUsesSize = false}) {
    box = PdfRect(0, 0, constraints.maxWidth, height);
  }

  @override
  void paint(pw.Context context) {
    super.paint(context);
    final b = box!;
    final f = font.getFont(context);
    final c = context.canvas;
    final baseline = b.bottom + height * 0.3;
    final xHeight = fontSize * 0.48;
    final ascender = fontSize * 0.78;
    // Lignes guides : ligne de base, hauteur des minuscules, hampes.
    c
      ..saveContext()
      ..setStrokeColor(PdfColors.grey500)
      ..setLineWidth(0.6)
      ..drawLine(b.left, baseline, b.right, baseline)
      ..strokePath()
      ..setStrokeColor(PdfColors.blue200)
      ..setLineWidth(0.4)
      ..setLineDashPattern([3, 2])
      ..drawLine(b.left, baseline + xHeight, b.right, baseline + xHeight)
      ..strokePath()
      ..setStrokeColor(PdfColors.grey300)
      ..drawLine(b.left, baseline + ascender, b.right, baseline + ascender)
      ..strokePath()
      ..restoreContext();
    final w = f.stringMetrics(text).advanceWidth * fontSize;
    final step = w + fontSize * 0.7;
    var x = b.left + 6;
    // Modèle plein.
    c
      ..saveContext()
      ..setFillColor(PdfColors.black)
      ..drawString(f, fontSize, text, x, baseline)
      ..restoreContext();
    x += step;
    // Copies en pointillés à repasser.
    c
      ..saveContext()
      ..setStrokeColor(PdfColors.grey600)
      ..setLineWidth(0.7)
      ..setLineDashPattern([1.2, 1.6]);
    while (x + w < b.right - 4) {
      c.drawString(f, fontSize, text, x, baseline, mode: PdfTextRenderingMode.stroke);
      x += step;
    }
    c.restoreContext();
  }
}

/// Fiches de tracé : pour chaque lettre (ou graphème), une ligne en script
/// (Andika) et une ligne en cursive (Playwrite France).
Future<Uint8List> buildTracingWorksheetPdf({
  required List<String> letters,
  required String childName,
  required ReportFonts fonts,
}) async {
  final doc = pw.Document(title: 'Fiches de tracé', author: 'Le Royaume Magique de Kenza');
  doc.addPage(
    pw.MultiPage(
      theme: fonts.theme,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (ctx) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Je trace mes lettres',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _accent),
            ),
            pw.Text('Prénom : $childName', style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
      ),
      build: (ctx) => [
        if (letters.isEmpty)
          _p('Pas encore de lettres introduites : la fiche se remplira au fil des activités.')
        else ...[
          _p(
            'Repasse les lettres en pointillés avec un crayon, en partant du modèle à gauche. '
            'Ligne 1 : lettres scriptes. Ligne 2 : lettres attachées (cursive).',
            size: 9,
            color: PdfColors.grey700,
          ),
          for (final l in letters) ...[
            pw.SizedBox(height: 6),
            _TraceLine(l, fonts.regular),
            _TraceLine(l, fonts.cursive, fontSize: 30),
          ],
        ],
      ],
    ),
  );
  return doc.save();
}

/// Fiche de lecture : mots déchiffrables et pseudo-mots (« mots magiques »).
Future<Uint8List> buildReadingWorksheetPdf({
  required List<String> words,
  required List<String> pseudoWords,
  required String childName,
  required ReportFonts fonts,
}) async {
  final doc = pw.Document(title: 'Fiche de lecture', author: 'Le Royaume Magique de Kenza');
  pw.Widget grid(List<String> items) => pw.Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      for (final w in items)
        pw.Container(
          width: 155,
          padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
          ),
          alignment: pw.Alignment.center,
          child: pw.Text(w, style: pw.TextStyle(font: fonts.regular, fontSize: 26)),
        ),
    ],
  );
  doc.addPage(
    pw.MultiPage(
      theme: fonts.theme,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (ctx) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Je lis des mots',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _accent),
            ),
            pw.Text('Prénom : $childName', style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
      ),
      build: (ctx) => [
        _p(
          'Mots composés uniquement des sons déjà découverts. L’adulte écoute et aide si besoin ; '
          'les mots magiques (inventés) se lisent en assemblant les sons.',
          size: 9,
          color: PdfColors.grey700,
        ),
        _h('Mots'),
        if (words.isEmpty) _p('Pas encore de mots déchiffrables avec les sons découverts.') else grid(words),
        _h('Mots magiques (pseudo-mots)'),
        if (pseudoWords.isEmpty) _p('Pas encore de pseudo-mots déchiffrables.') else grid(pseudoWords),
      ],
    ),
  );
  return doc.save();
}
