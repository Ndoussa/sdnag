import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/local_db_helper_web.dart';
import '../export/pdf_export.dart';
import '../export/json_export.dart';
import '../services/export_logger.dart';
import '../widgets/filtrage_avance.dart';
import '../widgets/page_detail_acte_a4.dart';

class PageActes extends StatefulWidget {
  const PageActes({super.key});
  @override
  State<PageActes> createState() => _PageActesState();
}

class _PageActesState extends State<PageActes> {
  List<Map<String, dynamic>> tous = [];
  List<Map<String, dynamic>> filtres = [];
  String periode = 'Tout';

  @override
  void initState() {
    super.initState();
    chargerActes();
  }

  Future<void> chargerActes() async {
    final raw = await LocalDBHelperWeb.getActesNaissance();
    final all = raw
        .where((e) => e.value is Map)
        .map((e) => Map<String, dynamic>.from(e.value as Map))
        .toList();

    setState(() {
      tous = all;
      filtrerParPeriode();
    });
  }

  void filtrerParPeriode() {
    DateTime now = DateTime.now();
    DateTime debut;

    switch (periode) {
      case 'Aujourd\'hui':
        debut = DateTime(now.year, now.month, now.day);
        break;
      case 'Cette semaine':
        debut = now.subtract(Duration(days: now.weekday - 1));
        break;
      case 'Ce mois':
        debut = DateTime(now.year, now.month, 1);
        break;
      default:
        filtres = [...tous];
        return;
    }

    setState(() {
      filtres = tous.where((a) {
        final d = DateTime.tryParse(a['date_naissance'] ?? '');
        return d != null && d.isAfter(debut.subtract(const Duration(seconds: 1)));
      }).toList();
    });
  }

  void filtrerAvancee(String? year, int? month, String query) {
    final q = query.toLowerCase();
    setState(() {
      filtres = tous.where((a) {
        final date = DateTime.tryParse(a['date_naissance'] ?? '');
        final nom = (a['nom_enfant'] ?? '').toString().toLowerCase();
        final prenom = (a['prenom_enfant'] ?? '').toString().toLowerCase();
        final lieu = (a['lieu_naissance'] ?? '').toString().toLowerCase();
        final nomPere = (a['nom_pere'] ?? '').toString().toLowerCase();
        final nomMere = (a['nom_mere'] ?? '').toString().toLowerCase();
        final texte = "$nom $prenom $lieu $nomPere $nomMere";

        bool match = texte.contains(q);
        if (year != null) match = match && date?.year.toString() == year;
        if (month != null) match = match && date?.month == month;

        return match;
      }).toList();
    });
  }

  void afficherActeDetail(Map<String, dynamic> acte) {
    showDialog(
      context: context,
      builder: (_) => PageDetailActeA4(acte: acte),
    );
  }

  String formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final d = DateTime.tryParse(iso);
    return d != null ? DateFormat('dd/MM/yyyy').format(d) : '—';
  }

  String formatHeure(String? heure) {
    if (heure == null || heure.isEmpty) return '—';
    return heure;
  }

  Color getColorByStatut(String? statut) {
    switch (statut) {
      case 'Validé':
        return Colors.green;
      case 'En attente':
        return Colors.orange;
      case 'Rejeté':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData getIconByStatut(String? statut) {
    switch (statut) {
      case 'Validé':
        return Icons.check_circle;
      case 'En attente':
        return Icons.pending;
      case 'Rejeté':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = tous.length;
    final visibles = filtres.length;
    final valides = filtres.where((a) => a['statut_validation'] == 'Validé').length;
    final enAttente = filtres.where((a) => a['statut_validation'] == 'En attente').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("🧾 Registre des actes de naissance provisoires"),
        backgroundColor: Colors.blue.shade700,
        elevation: 2,
        actions: [
          IconButton(
            tooltip: "Exporter en PDF",
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              await PDFExport.exporterActes(context, filtres);
              await ExportLogger.ajouter("PDF", filtres.length);
              setState(() {});
            },
          ),
          IconButton(
            tooltip: "Exporter JSON local",
            icon: const Icon(Icons.file_download),
            onPressed: () async {
              NDXExport.exporterNDX(filtres);
              await ExportLogger.ajouter("JSON", filtres.length);
              setState(() {});
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statistiques et filtres rapides
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Statistiques
                    Row(
                      children: [
                        _buildStatCard('Total', total, Icons.list_alt, Colors.blue),
                        const SizedBox(width: 12),
                        _buildStatCard('Visibles', visibles, Icons.visibility, Colors.purple),
                        const SizedBox(width: 12),
                        _buildStatCard('Validés', valides, Icons.verified, Colors.green),
                        const SizedBox(width: 12),
                        _buildStatCard('En attente', enAttente, Icons.pending, Colors.orange),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Filtrage rapide
                    Row(
                      children: [
                        const Icon(Icons.filter_list, color: Colors.blue),
                        const SizedBox(width: 8),
                        const Text('Période:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: periode,
                          items: const [
                            'Tout',
                            'Aujourd\'hui',
                            'Cette semaine',
                            'Ce mois'
                          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => periode = val);
                              filtrerParPeriode();
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),
            
            // Recherche avancée
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FiltrageAvance(onFiltrer: filtrerAvancee),
              ),
            ),

            const SizedBox(height: 16),

            const Divider(),

            // En-tête de la liste
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Text(
                    "Liste des actes de naissance provisoires",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    "$visibles acte(s) trouvé(s)",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Liste des actes
            Expanded(
              child: filtres.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            "Aucun acte de naissance trouvé",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtres.length,
                      itemBuilder: (_, i) {
                        final a = filtres[i];
                        final statut = a['statut_validation'] ?? 'En attente';
                        
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: getColorByStatut(statut).withOpacity(0.1),
                                shape: BoxShape.circle,
                                border: Border.all(color: getColorByStatut(statut)),
                              ),
                              child: Icon(
                                getIconByStatut(statut),
                                color: getColorByStatut(statut),
                                size: 24,
                              ),
                            ),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      "${a['nom_enfant']} ${a['prenom_enfant'] ?? ''}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Chip(
                                      label: Text(
                                        statut,
                                        style: const TextStyle(color: Colors.white, fontSize: 10),
                                      ),
                                      backgroundColor: getColorByStatut(statut),
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ],
                                ),
                                if (a['sexe_enfant'] != null)
                                  Text(
                                    'Sexe: ${a['sexe_enfant']}',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  "📍 Né(e) le ${formatDate(a['date_naissance'])} à ${formatHeure(a['heure_naissance'])}",
                                  style: TextStyle(fontSize: 13),
                                ),
                                Text(
                                  "🏥 ${a['lieu_naissance'] ?? 'Lieu non spécifié'}",
                                  style: TextStyle(fontSize: 13),
                                ),
                                if (a['nom_pere'] != null || a['nom_mere'] != null)
                                  Text(
                                    "👨‍👩‍👧‍👦 ${a['prenom_pere'] ?? ''} ${a['nom_pere'] ?? ''} et ${a['prenom_mere'] ?? ''} ${a['nom_mere'] ?? ''}",
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                if (a['poids_naissance'] != null || a['taille_naissance'] != null)
                                  Text(
                                    "📊 ${a['poids_naissance'] ?? '?'}kg • ${a['taille_naissance'] ?? '?'}cm",
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                  ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.visibility, color: Colors.blue),
                              onPressed: () => afficherActeDetail(a),
                            ),
                            onTap: () => afficherActeDetail(a),
                          ),
                        );
                      },
                    ),
            ),

            const Divider(),

            // Historique des exports
            FutureBuilder(
              future: ExportLogger.recuperer(),
              builder: (context, snapshot) {
                final historique = snapshot.data ?? [];
                if (historique.isEmpty) return const SizedBox();
                return Card(
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "📋 Historique des exportations récentes",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ...historique.take(3).map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text("• $e"),
                        )),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () async {
                              await ExportLogger.effacer();
                              setState(() {});
                            },
                            icon: const Icon(Icons.delete, size: 16),
                            label: const Text("Effacer l'historique"),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          border: Border(top: BorderSide(color: Colors.grey.shade300)),
        ),
        child: const Text(
          "🏥 Système hospitalier numérique – Hôpital Central de Soa ©2025",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, int count, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(height: 4),
            Text(
              count.toString(),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 10, color: color),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}