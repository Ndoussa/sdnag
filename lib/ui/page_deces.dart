// ignore_for_file: unused_import

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../database/local_db_helper_web.dart';

class PageDeces extends StatefulWidget {
  const PageDeces({super.key});

  @override
  State<PageDeces> createState() => _PageDecesState();
}

class _PageDecesState extends State<PageDeces> {
  List<Map<String, dynamic>> tousLesDeces = [];
  List<Map<String, dynamic>> decesFiltres = [];

  String recherche = "";
  DateTime? dateFiltrage;
  String? filtreSexe;

  @override
  void initState() {
    super.initState();
    chargerDeces();
  }

  Future<void> chargerDeces() async {
    final result = await LocalDBHelperWeb.getDeces();
    final all = result.map((e) => e.value).toList();
    setState(() {
      tousLesDeces = all;
      decesFiltres = all;
    });
  }

  void filtrerDeces(String valeurRecherche, DateTime? date, {String? sexe}) {
    final r = valeurRecherche.toLowerCase();
    setState(() {
      recherche = r;
      dateFiltrage = date;
      filtreSexe = sexe;
      decesFiltres = tousLesDeces.where((d) {
        final nom = (d['nom_enfant'] ?? '').toLowerCase();
        final lieu = (d['lieu_deces'] ?? '').toLowerCase();
        final dateD = d['date_deces']?.substring(0, 10);
        final sexeOK = sexe == null || d['sexe'] == sexe;
        final matchNomLieu = nom.contains(r) || lieu.contains(r);
        final matchDate = date == null || dateD == DateFormat('yyyy-MM-dd').format(date);
        return matchNomLieu && matchDate && sexeOK;
      }).toList();
    });
  }

  void afficherDetails(Map<String, dynamic> deces) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Détails du nouveau-né"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("👶 Nom : ${deces['nom_enfant'] ?? '—'}"),
            Text("Sexe : ${deces['sexe'] ?? '—'}"),
            Text("Date naissance : ${deces['date_naissance']?.split('T').first ?? '—'}"),
            Text("Décès : ${deces['date_deces']?.split('T').first ?? '—'}"),
            Text("Lieu décès : ${deces['lieu_deces'] ?? '—'}"),
            if ((deces['cause'] ?? "").isNotEmpty) Text("Cause : ${deces['cause']}"),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Fermer")),
        ],
      ),
    );
  }

  Future<void> imprimerHistorique() async {
    final pdf = pw.Document();
    final dateExport = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          pw.Header(
            level: 0,
            child: pw.Text("Historique des décès – Hôpital général de la ville",
                style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          ),
          pw.Text("Période : ${dateFiltrage != null ? DateFormat('dd/MM/yyyy').format(dateFiltrage!) : 'Toutes'}"),
          pw.Text("Sexe : ${filtreSexe ?? 'Tous'} – Total : ${decesFiltres.length} enregistrement(s)"),
          pw.SizedBox(height: 12),
          ...decesFiltres.map((d) {
            final nom = d['nom_enfant'] ?? '—';
            final sexe = d['sexe'] ?? '—';
            final naissance = d['date_naissance']?.split('T').first ?? '—';
            final deces = d['date_deces']?.split('T').first ?? '—';
            final lieu = d['lieu_deces'] ?? '—';
            final cause = (d['cause'] ?? '').isNotEmpty ? d['cause'] : 'Non précisée';

            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 6),
              child: pw.Text(
                "👶 $nom ($sexe) – Né(e) le $naissance – Décès le $deces à $lieu\n💬 Cause : $cause",
                style: const pw.TextStyle(fontSize: 10),
              ),
            );
          }),
          pw.SizedBox(height: 20),
         pw.Text("Document horodaté le $dateExport",
    style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic)),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: "historique_deces.pdf",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📋 Décès enregistrés"),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: "Imprimer en PDF",
            onPressed: imprimerHistorique,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🎛️ Filtres
            Row(children: [
              Expanded(
                flex: 3,
                child: TextField(
                  onChanged: (val) => filtrerDeces(val, dateFiltrage, sexe: filtreSexe),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: "Rechercher (nom ou lieu)",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: filtreSexe,
                  decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Sexe"),
                  items: const [
                    DropdownMenuItem(value: null, child: Text("Tous")),
                    DropdownMenuItem(value: "M", child: Text("Masculin")),
                    DropdownMenuItem(value: "F", child: Text("Féminin")),
                  ],
                  onChanged: (val) => filtrerDeces(recherche, dateFiltrage, sexe: val),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: const Text("Date"),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) filtrerDeces(recherche, picked, sexe: filtreSexe);
                },
              ),
            ]),
            const SizedBox(height: 20),
            // 📄 Liste
            Expanded(
              child: decesFiltres.isEmpty
                  ? const Center(child: Text("Aucun décès enregistré"))
                  : ListView.separated(
                      itemCount: decesFiltres.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final d = decesFiltres[index];
                        final date = d['date_deces']?.split('T').first ?? "Date inconnue";
                        final lieu = d['lieu_deces'] ?? "Lieu inconnu";
                        final cause = d['cause']?.isNotEmpty == true ? d['cause'] : "Cause non précisée";
                        return ListTile(
                          leading: const Icon(Icons.healing, color: Colors.redAccent),
                          title: Text("📅 $date — 📍 $lieu"),
                          subtitle: Text("💬 $cause"),
                          trailing: IconButton(
                            icon: const Icon(Icons.visibility),
                            onPressed: () => afficherDetails(d),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
