import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class PDFExport {
  /// Exporte tous les actes sous forme de registre
  static Future<void> exporterActes(BuildContext context, List<Map<String, dynamic>> actes) async {
    final pdf = pw.Document();
    final dateExport = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

    final header = pw.Container(
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 1)),
      ),
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("RÉPUBLIQUE DU CAMEROUN", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("Paix – Travail – Patrie", style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.Column(
            children: [
              pw.Text("HÔPITAL CENTRAL DE SOA", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("BP 123, Soa – Tél: (237) 222 22 20 15", style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
        ],
      ),
    );

    final headers = [
      'N°', 'Nom', 'Prénom', 'Sexe', 'Date Naiss.', 'Lieu', 'Centre', 'Statut'
    ];

    final rows = actes.map((a) {
      return [
        a['id_acte']?.toString() ?? '—',
        a['nom_enfant'] ?? '—',
        a['prenom_enfant'] ?? '',
        a['sexe'] == 'M' ? 'M' : 'F',
        DateFormat('dd/MM/yyyy').format(DateTime.tryParse(a['date_naissance'] ?? '') ?? DateTime(2000)),
        a['lieu_naissance'] ?? '—',
        a['centre'] ?? '—',
        a['statut_validation'] ?? 'Non validé',
      ];
    }).toList();

    // ignore: deprecated_member_use
    final table = pw.Table.fromTextArray(
      headers: headers,
      data: rows,
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      cellAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.center,
        4: pw.Alignment.center,
        5: pw.Alignment.centerLeft,
        6: pw.Alignment.centerLeft,
        7: pw.Alignment.center,
      },
      border: pw.TableBorder.all(width: 0.5, color: PdfColors.grey600),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 10),
    );

    final footer = pw.Center(
      child: pw.Text(
        "Archivé via le système hospitalier numérique – Hôpital Central de Soa\n© ${DateTime.now().year} - Tous droits réservés",
        style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic),
        textAlign: pw.TextAlign.center,
      ),
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          header,
          pw.SizedBox(height: 16),
          pw.Text("REGISTRE DES ACTES DE NAISSANCE", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline)),
          pw.SizedBox(height: 8),
          pw.Text("Date d’exportation : $dateExport"),
          pw.Text("Total : ${actes.length} acte(s) enregistré(s)"),
          pw.SizedBox(height: 16),
          table,
          pw.SizedBox(height: 20),
          footer
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  /// Génère le PDF d'un seul acte individuel
  static Future<Uint8List> genererActePDF(Map<String, dynamic> acte) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy');

    final header = pw.Container(
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 1)),
      ),
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("RÉPUBLIQUE DU CAMEROUN", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("Paix – Travail – Patrie", style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.Column(
            children: [
              pw.Text("HÔPITAL CENTRAL DE SOA", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("BP 123, Soa – Tél: (237) 222 22 20 15", style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
        ],
      ),
    );

    final section = <pw.Widget>[
      pw.SizedBox(height: 16),
      pw.Center(
        child: pw.Text(
          "DÉCLARATION DE NAISSANCE",
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline),
        ),
      ),
      pw.SizedBox(height: 16),
      _row("Nom de l’enfant", "${acte['prenom_enfant']} ${acte['nom_enfant']}"),
      _row("Sexe", acte['sexe'] == 'M' ? 'Masculin' : 'Féminin'),
      _row("Date de naissance", dateFormat.format(DateTime.parse(acte['date_naissance']))),
      _row("Heure de naissance", acte['heure_naissance'] ?? ""),
      _row("Lieu de naissance", acte['lieu_naissance'] ?? "—"),
      _row("Nom de la mère", acte['nom_mere'] ?? "—"),
      _row("Nom du père", acte['nom_pere'] ?? "—"),
    ];

    if ((acte['date_deces'] ?? "").toString().isNotEmpty) {
      section.addAll([
        pw.SizedBox(height: 16),
        pw.Text("⚰️ DÉCÈS DÉCLARÉ", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.red)),
        _row("Date du décès", dateFormat.format(DateTime.parse(acte['date_deces']))),
        _row("Heure du décès", acte['heure_deces'] ?? ""),
        _row("Lieu du décès", acte['lieu_deces'] ?? "—"),
        _row("Cause", acte['cause'] ?? "Non spécifiée"),
      ]);
    }

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(25),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            header,
            ...section,
            pw.SizedBox(height: 30),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                pw.Column(
                  children: [
                    pw.Text("Signature du médecin", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 20),
                    pw.Container(height: 1, width: 120, color: PdfColors.black),
                    pw.Text("Dr. Ngoa Ekele", style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text("Fait à Soa, le ${dateFormat.format(DateTime.now())}"),
                    pw.SizedBox(height: 20),
                    pw.Container(height: 1, width: 120, color: PdfColors.black),
                    pw.Text("Officier d’état civil", style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }

   static pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 150,
            child: pw.Text(
              "$label :",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  static Future<void> exporterActeSeul(BuildContext context, Map<String, dynamic> archive) async {}

  static Future<void> exporterArchives(BuildContext context, List<Map<String, dynamic>> archivesFiltrees) async {}
}

