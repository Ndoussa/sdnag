import 'package:flutter/material.dart';

class FiltrageAvance extends StatefulWidget {
  final void Function(String? year, int? month, String query) onFiltrer;

  const FiltrageAvance({super.key, required this.onFiltrer});

  @override
  State<FiltrageAvance> createState() => _FiltrageAvanceState();
}

class _FiltrageAvanceState extends State<FiltrageAvance> {
  String query = '';
  String? selectedYear;
  int? selectedMonth;

  final List<String> annees = List.generate(10, (i) => (DateTime.now().year - i).toString());
  final List<String> mois = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("🔍 Recherche avancée", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(labelText: "Mot-clé (nom, lieu...)"),
                onChanged: (val) {
                  setState(() => query = val.trim());
                  widget.onFiltrer(selectedYear, selectedMonth, query);
                },
              ),
            ),
            const SizedBox(width: 10),
            DropdownButton<String>(
              value: selectedYear,
              hint: const Text("Année"),
              items: [null, ...annees].map((y) {
                return DropdownMenuItem(
                  value: y,
                  child: Text(y ?? "Toutes"),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => selectedYear = val);
                widget.onFiltrer(selectedYear, selectedMonth, query);
              },
            ),
            const SizedBox(width: 10),
            DropdownButton<int>(
              value: selectedMonth,
              hint: const Text("Mois"),
              items: [null, ...List.generate(12, (i) => i + 1)].map((m) {
                return DropdownMenuItem(
                  value: m,
                  child: Text(m != null ? mois[m - 1] : "Tous"),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => selectedMonth = val);
                widget.onFiltrer(selectedYear, selectedMonth, query);
              },
            ),
          ],
        ),
      ],
    );
  }
}
