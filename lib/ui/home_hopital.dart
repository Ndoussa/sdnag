// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sdnag/ui/page_declaration.dart';
import 'package:sdnag/ui/page_actes.dart';
import 'package:sdnag/ui/page_deces.dart';
import 'package:sdnag/ui/page_export.dart';
import 'package:sdnag/ui/page_archives.dart';
import 'package:sdnag/ui/page_statistiques.dart';
import 'package:sdnag/ui/page_parametres.dart';
import '../widgets/menu_item.dart';
import '../database/local_db_helper_web.dart';

class HomeHopital extends StatefulWidget {
  const HomeHopital({super.key});

  @override
  State<HomeHopital> createState() => _HomeHopitalState();
}

class _HomeHopitalState extends State<HomeHopital> {
  int totalNaissances = 0;
  int totalDeces = 0;
  int totalActesValides = 0;
  late DateTime _currentTime;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _startTimer();
    _chargerStatistiques();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  Future<void> _chargerStatistiques() async {
    final naissances = await LocalDBHelperWeb.getNaissances();
    final deces = await LocalDBHelperWeb.getDeces();
    final actes = await LocalDBHelperWeb.getActesNaissance();
    
    final actesValides = actes.where((acte) {
      final data = acte.value as Map<String, dynamic>?;
      return data?['statut_validation'] == 'Validé';
    }).length;

    setState(() {
      totalNaissances = naissances.length;
      totalDeces = deces.length;
      totalActesValides = actesValides;
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE d MMMM y', 'fr_FR');
    final timeFormat = DateFormat('HH:mm:ss');
    // ignore: unused_local_variable
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header ultra-minimaliste
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.blue.shade800,
                  Colors.blue.shade600,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  // Logo et titre
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.local_hospital,
                      color: Colors.blue,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "SYSTÈME HOSPITALIER NUMÉRIQUE",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          "Hôpital Central de Soa • ${dateFormat.format(_currentTime)}",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Indicateurs ultra-compacts
                  Row(
                    children: [
                      _buildMicroStat("N", totalNaissances, Colors.green),
                      const SizedBox(width: 6),
                      _buildMicroStat("A", totalActesValides, Colors.blue),
                      const SizedBox(width: 6),
                      _buildMicroStat("D", totalDeces, Colors.red),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bannière d'information
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  timeFormat.format(_currentTime),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                    fontFamily: 'monospace',
                  ),
                ),
                const Spacer(),
                Text(
                  "Service de Maternité • Actif",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
          ),

          // SECTION PRINCIPALE : GRILLE DES MODULES
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final containerWidth = constraints.maxWidth;
                  int crossAxisCount;
                  
                  // Calcul adaptatif du nombre de colonnes
                  if (containerWidth > 1400) {
                    crossAxisCount = 4;
                  } else if (containerWidth > 1000) {
                    crossAxisCount = 3;
                  } else if (containerWidth > 700) {
                    crossAxisCount = 2;
                  } else {
                    crossAxisCount = 1;
                  }

                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: _calculateAspectRatio(crossAxisCount),
                    children: [
                      // === GESTION DES NAISSANCES ===
                      _buildModuleCard(
                        icon: Icons.child_friendly,
                        title: "DÉCLARATION DE NAISSANCE",
                        subtitle: "Enregistrement des nouvelles naissances",
                        description: "Formulaire complet pour déclarer une naissance avec informations détaillées sur l'enfant et les parents",
                        color: Colors.green,
                        count: totalNaissances,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PageDeclaration())),
                        iconBackground: Colors.green.shade50,
                      ),

                      _buildModuleCard(
                        icon: Icons.assignment_rounded,
                        title: "GESTION DES ACTES",
                        subtitle: "Actes de naissance provisoires",
                        description: "Consultation, validation et gestion des actes de naissance générés automatiquement",
                        color: Colors.blue,
                        count: totalActesValides,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PageActes())),
                        iconBackground: Colors.blue.shade50,
                      ),

                      // === GESTION DES DÉCÈS ===
                      _buildModuleCard(
                        icon: Icons.flag_rounded,
                        title: "DÉCLARATION DE DÉCÈS",
                        subtitle: "Enregistrement des décès néonatals",
                        description: "Déclaration des décès avec rattachement aux dossiers de naissance existants",
                        color: Colors.red,
                        count: totalDeces,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PageDeces())),
                        iconBackground: Colors.red.shade50,
                      ),

                      // === ARCHIVAGE ET DONNÉES ===
                      _buildModuleCard(
                        icon: Icons.archive_rounded,
                        title: "ARCHIVES NUMÉRIQUES",
                        subtitle: "Système d'archivage sécurisé",
                        description: "Accès à l'historique complet avec recherche avancée et gestion des archives",
                        color: Colors.orange,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PageArchives())),
                        iconBackground: Colors.orange.shade50,
                      ),

                      _buildModuleCard(
                        icon: Icons.import_export_rounded,
                        title: "EXPORT DES DONNÉES",
                        subtitle: "Transfert vers l'état civil",
                        description: "Export multi-formats (PDF, JSON) pour transmission sécurisée des données",
                        color: Colors.purple,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PageExport())),
                        iconBackground: Colors.purple.shade50,
                      ),

                      // === ADMINISTRATION ===
                      _buildModuleCard(
                        icon: Icons.analytics_rounded,
                        title: "TABLEAU DE BORD",
                        subtitle: "Statistiques et indicateurs",
                        description: "Analyses détaillées, rapports de performance et indicateurs d'activité",
                        color: Colors.indigo,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PageStatistiques())),
                        iconBackground: Colors.indigo.shade50,
                      ),

                      _buildModuleCard(
                        icon: Icons.settings_rounded,
                        title: "PARAMÈTRES SYSTÈME",
                        subtitle: "Configuration de l'application",
                        description: "Gestion des utilisateurs, préférences et configuration du système",
                        color: Colors.grey,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PageParametres())),
                        iconBackground: Colors.grey.shade50,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Footer minimaliste
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.verified_user, size: 14, color: Colors.green.shade600),
                    const SizedBox(width: 6),
                    Text(
                      "Système Certifié • v2.0",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Text(
                  "Hôpital Central de Soa © 2025",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMicroStat(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            "$count",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
    required Color color,
    int? count,
    required VoidCallback onTap,
    required Color iconBackground,
  }) {
    return Card(
      elevation: 4,
      shadowColor: color.withOpacity(0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              color.withOpacity(0.03),
            ],
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête avec icône et badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: iconBackground,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          color: color,
                          size: 24,
                        ),
                      ),
                      const Spacer(),
                      if (count != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            count.toString(),
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Titre et sous-titre
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Description
                  Expanded(
                    child: Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Indicateur d'action
                  Row(
                    children: [
                      Text(
                        "Accéder",
                        style: TextStyle(
                          fontSize: 12,
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: color,
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _calculateAspectRatio(int crossAxisCount) {
    switch (crossAxisCount) {
      case 1:
        return 1.4;
      case 2:
        return 1.3;
      case 3:
        return 1.2;
      case 4:
        return 1.1;
      default:
        return 1.3;
    }
  }
}