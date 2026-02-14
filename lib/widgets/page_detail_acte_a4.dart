import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PageDetailActeA4 extends StatelessWidget {
  final Map<String, dynamic> acte;

  const PageDetailActeA4({super.key, required this.acte});

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final d = DateTime.tryParse(iso);
    return d != null ? DateFormat('dd/MM/yyyy').format(d) : '—';
  }

  Widget _champ(String label, String? value, {double width = 160}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: width, child: Text("$label :", style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value ?? '—')),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> content) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("📌 $title", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
          const SizedBox(height: 4),
          ...content,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool estDecede = (acte['date_deces'] ?? '').toString().isNotEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.all(30),
      child: Container(
        color: Colors.white,
        width: 800,
        padding: const EdgeInsets.all(28),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text("RÉPUBLIQUE DU CAMEROUN\nPaix – Travail – Patrie",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              Text(
                "CENTRE D’ÉTAT CIVIL : ${acte['centre'] ?? '—'}\n"
                "ARRONDISSEMENT : ${acte['arrondissement'] ?? '—'}\n"
                "DÉPARTEMENT : ${acte['departement'] ?? '—'}\n"
                "RÉGION : ${acte['region'] ?? '—'}",
                style: const TextStyle(fontSize: 13),
              ),
              const Divider(height: 30),
              const Center(
                child: Text("ACTE DE NAISSANCE",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
              ),
              const SizedBox(height: 20),

              _section("IDENTITÉ DE L’ENFANT", [
                _champ("Nom complet", "${acte['nom_enfant']} ${acte['prenom_enfant']}"),
                _champ("Sexe", acte['sexe'] == 'M' ? 'Masculin' : 'Féminin'),
                _champ("Date de naissance", _formatDate(acte['date_naissance'])),
                _champ("Heure de naissance", acte['heure_naissance']),
                _champ("Lieu de naissance", acte['lieu_naissance']),
                _champ("Nationalité", acte['nationalite_enfant']),
              ]),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _section("MÈRE", [
                    _champ("Nom", acte['nom_mere']),
                    _champ("Profession", acte['profession_mere']),
                    _champ("Nationalité", acte['nationalite_mere']),
                    _champ("Résidence", acte['residence_mere']),
                  ])),
                  const SizedBox(width: 24),
                  Expanded(child: _section("PÈRE", [
                    _champ("Nom", acte['nom_pere']),
                    _champ("Profession", acte['profession_pere']),
                    _champ("Nationalité", acte['nationalite_pere']),
                    _champ("Résidence", acte['residence_pere']),
                  ])),
                ],
              ),

              _section("DÉCLARATION", [
                _champ("Déclarant", acte['nom_declarant']),
                _champ("Qualité", acte['qualite_declarant']),
                _champ("Date", _formatDate(acte['date_declaration'])),
                _champ("Signature déclarant", acte['signature_declarant']),
              ]),

              if (estDecede)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("⚰️ MENTION : ENFANT DÉCÉDÉ", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      _champ("Date du décès", _formatDate(acte['date_deces'])),
                      _champ("Heure", acte['heure_deces']),
                      _champ("Lieu", acte['lieu_deces']),
                      _champ("Cause", acte['cause']),
                    ],
                  ),
                ),

              _section("CERTIFICATION", [
                _champ("Officier d’état civil", acte['officier']),
                _champ("Secrétaire", acte['secretaire']),
                _champ("Signature de l’officier", acte['signature_officier']),
              ]),

              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "Délivré à Soa, le ${DateFormat('dd/MM/yyyy').format(DateTime.now())}",
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "📘 Ce document est généré par le système hospitalier numérique – Hôpital Central de Soa",
                style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Fermer", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
