import 'package:flutter/material.dart';

class PageExport extends StatefulWidget {
  const PageExport({super.key});

  @override
  State<PageExport> createState() => _PageExportState();
}

class _PageExportState extends State<PageExport> {
  bool enCours = false;
  String? resultat;

  Future<void> simulerExport(String type) async {
    setState(() {
      enCours = true;
      resultat = null;
    });

    // 🎯 Simulation de traitement
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      enCours = false;
      resultat = "Export $type réalisé avec succès.";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Exporter les données")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Choisissez un type d’export",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () => simulerExport("USB"),
                  icon: const Icon(Icons.usb),
                  label: const Text("Exporter vers USB"),
                ),
                ElevatedButton.icon(
                  onPressed: () => simulerExport("Réseau"),
                  icon: const Icon(Icons.wifi),
                  label: const Text("Exporter via Réseau"),
                ),
              ],
            ),
            const SizedBox(height: 30),
            if (enCours) const CircularProgressIndicator(),
            if (resultat != null)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(resultat!, style: const TextStyle(color: Colors.green)),
              )
          ],
        ),
      ),
    );
  }
}
