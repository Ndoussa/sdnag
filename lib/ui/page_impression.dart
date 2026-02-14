import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PageImpressionDeclaration extends StatelessWidget {
  final Map<String, dynamic> naissance;
  final bool decede;

  const PageImpressionDeclaration({
    super.key,
    required this.naissance,
    required this.decede,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Impression de Déclaration"),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => _imprimerDocument(context),
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _genererPDF(context),
          ),
        ],
      ),
      body: PdfPreview(
        build: (format) => _genererPDFDocument(),
      ),
    );
  }

  Future<void> _imprimerDocument(BuildContext context) async {
    try {
      await Printing.layoutPdf(
        onLayout: (format) => _genererPDFDocument(),
      );
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur d'impression : ${e.toString()}")),
      );
    }
  }

  Future<void> _genererPDF(BuildContext context) async {
    final pdf = await _genererPDFDocument();
    final fileName = "Declaration_${naissance['nom_enfant']}_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf";

    await Printing.sharePdf(
      bytes: pdf,
      filename: fileName,
    );
  }

  Future<Uint8List> _genererPDFDocument() async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy');

    final entete = pw.Container(
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(width: 1)),
      ),
      padding: const pw.EdgeInsets.only(bottom: 15),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("RÉPUBLIQUE DU CAMEROUN", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("Paix - Travail - Patrie", style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.Column(
            children: [
              pw.Text("HÔPITAL CENTRAL DE YAOUNDÉ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("BP 87, Yaoundé - Tél: (237) 222 22 20 15", style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.SizedBox(width: 50),
        ],
      ),
    );

    final contenu = <pw.Widget>[
      pw.Center(
        child: pw.Text("DÉCLARATION DE NAISSANCE",
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline)),
      ),
      pw.SizedBox(height: 20),
      _buildPdfRow("Numéro d'enregistrement", naissance['id']?.toString() ?? "HCY-XXXX"),
      _buildPdfRow("Nom de l'enfant", naissance['nom_enfant'] ?? ""),
      _buildPdfRow("Prénom de l'enfant", naissance['prenom_enfant'] ?? ""),
      _buildPdfRow("Sexe", naissance['sexe'] == 'M' ? 'Masculin' : 'Féminin'),
      _buildPdfRow("Date de naissance",
          naissance['date_naissance'] != null ? dateFormat.format(DateTime.parse(naissance['date_naissance'])) : ""),
      _buildPdfRow("Heure de naissance", naissance['heure_naissance'] ?? ""),
      _buildPdfRow("Lieu de naissance", naissance['lieu_naissance'] ?? "Hôpital Central de Yaoundé"),
      _buildPdfRow("Nom de la mère", naissance['nom_mere'] ?? ""),
      _buildPdfRow("Nom du père", naissance['nom_pere'] ?? ""),
    ];

    if (decede) {
      contenu.addAll([
        pw.SizedBox(height: 15),
        pw.Center(
          child: pw.Text("DÉCÈS DÉCLARÉ", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.red)),
        ),
        _buildPdfRow("Date du décès",
            naissance['date_deces'] != null ? dateFormat.format(DateTime.parse(naissance['date_deces'])) : ""),
        _buildPdfRow("Heure du décès", naissance['heure_deces'] ?? ""),
        _buildPdfRow("Lieu du décès", naissance['lieu_deces'] ?? "Hôpital Central de Yaoundé"),
        _buildPdfRow("Cause", naissance['cause'] ?? "Non spécifiée"),
      ]);
    }

    contenu.addAll([
      pw.SizedBox(height: 30),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          pw.Column(
            children: [
              pw.Text("Signature du médecin", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Container(
                decoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(width: 1, color: PdfColors.black)),
                ),
                width: 150,
                height: 1,
              ),
              pw.Text("Dr. Ngoa Ekele", style: pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.Column(
            children: [
              pw.Text("Fait à Yaoundé, le ${dateFormat.format(DateTime.now())}"),
              pw.SizedBox(height: 20),
              pw.Container(
                decoration: pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(width: 1, color: PdfColors.black)),
                ),
                width: 150,
                height: 1,
              ),
              pw.Text("Service de l'État Civil", style: pw.TextStyle(fontSize: 10)),
            ],
          ),
        ],
      ),
      pw.SizedBox(height: 10),
      pw.Center(
        child: pw.Text("Cachet de l'hôpital", style: pw.TextStyle(fontSize: 10)),
      ),
    ]);

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(20),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [entete, pw.SizedBox(height: 20), ...contenu],
        ),
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildPdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 160,
            child: pw.Text("$label :", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          ),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }
}
