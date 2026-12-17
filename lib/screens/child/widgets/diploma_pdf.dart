/// Diplôme imprimable (PDF) généré localement, partagé via le système.
library;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../core/rewards/rewards.dart';

String frenchDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Construit le PDF d'un diplôme (A4 paysage) avec la police Andika.
Future<Uint8List> buildDiplomaPdf({
  required Diploma diploma,
  required String childName,
  required String companionName,
  required ByteData regular,
  ByteData? bold,
  DateTime? date,
  PdfColor primary = const PdfColor.fromInt(0xFFB45BC9),
  PdfColor accent = const PdfColor.fromInt(0xFFFFC94D),
}) async {
  final base = pw.Font.ttf(regular);
  final strong = bold == null ? base : pw.Font.ttf(bold);
  final doc = pw.Document(
    title: diploma.title,
    author: 'Le Royaume Magique de $childName',
    theme: pw.ThemeData.withFont(base: base, bold: strong),
  );
  final when = frenchDate(date ?? DateTime.now());
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(28),
      build: (_) => pw.Container(
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: primary, width: 8),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(24)),
        ),
        padding: const pw.EdgeInsets.all(10),
        child: pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: accent, width: 3),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(18)),
          ),
          padding: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 30),
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
            children: [
              pw.Text('Le Royaume Magique', style: pw.TextStyle(fontSize: 22, color: primary)),
              pw.Text(
                diploma.title,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 38, fontWeight: pw.FontWeight.bold, color: PdfColors.grey900),
              ),
              pw.Text('décerné à', style: const pw.TextStyle(fontSize: 20, color: PdfColors.grey700)),
              pw.Text(
                childName,
                style: pw.TextStyle(fontSize: 54, fontWeight: pw.FontWeight.bold, color: primary),
              ),
              pw.Text(
                diploma.description,
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 20, color: PdfColors.grey800),
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Le $when', style: const pw.TextStyle(fontSize: 16, color: PdfColors.grey700)),
                  pw.Text(
                    '$companionName, la licorne du royaume',
                    style: const pw.TextStyle(fontSize: 16, color: PdfColors.grey700),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return doc.save();
}

/// Génère le diplôme et ouvre la feuille de partage (impression, enregistrement…).
Future<void> printDiploma({required Diploma diploma, required String childName, required String companionName}) async {
  final regular = await rootBundle.load('assets/fonts/Andika-Regular.ttf');
  final bold = await rootBundle.load('assets/fonts/Andika-Bold.ttf');
  final bytes = await buildDiplomaPdf(
    diploma: diploma,
    childName: childName,
    companionName: companionName,
    regular: regular,
    bold: bold,
  );
  await SharePlus.instance.share(
    ShareParams(
      title: diploma.title,
      files: [XFile.fromData(bytes, mimeType: 'application/pdf', name: 'diplome.pdf')],
      fileNameOverrides: ['diplome_${diploma.id}.pdf'],
    ),
  );
}
