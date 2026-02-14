import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/local_db_helper_web.dart';

class PageStatistiques extends StatefulWidget {
  const PageStatistiques({super.key});

  @override
  State<PageStatistiques> createState() => _PageStatistiquesState();
}

class _PageStatistiquesState extends State<PageStatistiques> {
  List<Map<String, dynamic>> _archives = [];
  bool _chargement = true;

  // Données statistiques
  int _totalNaissances = 0;
  int _totalActesValides = 0;
  int _naissancesCeMois = 0;
  int _naissancesSemaine = 0;
  Map<String, int> _repartitionMois = {};
  Map<String, int> _repartitionStatut = {};
  Map<String, int> _repartitionSexe = {};
  Map<String, int> _repartitionLieu = {};
  Map<String, int> _repartitionHeure = {};
  double _moyennePoids = 0;
  double _moyenneTaille = 0;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    try {
      final raw = await LocalDBHelperWeb.getActesNaissance();
      _archives = raw
          .where((e) => e.value is Map)
          .map((e) => Map<String, dynamic>.from(e.value as Map))
          .toList();

      _calculerStatistiques();
      setState(() {
        _chargement = false;
      });
    } catch (e) {
      setState(() {
        _chargement = false;
      });
    }
  }

  void _calculerStatistiques() {
    _totalNaissances = _archives.length;
    _totalActesValides = _archives.where((a) => a['statut_validation'] == 'Validé').length;

    final maintenant = DateTime.now();
    final debutMois = DateTime(maintenant.year, maintenant.month, 1);
    final debutSemaine = maintenant.subtract(Duration(days: maintenant.weekday - 1));

    _naissancesCeMois = _archives.where((a) {
      final date = DateTime.tryParse(a['date_naissance'] ?? '');
      return date != null && date.isAfter(debutMois);
    }).length;

    _naissancesSemaine = _archives.where((a) {
      final date = DateTime.tryParse(a['date_naissance'] ?? '');
      return date != null && date.isAfter(debutSemaine);
    }).length;

    // Répartition par mois
    _repartitionMois = {};
    for (var archive in _archives) {
      final date = DateTime.tryParse(archive['date_naissance'] ?? '');
      if (date != null) {
        final cle = DateFormat('MMM yyyy').format(date);
        _repartitionMois[cle] = (_repartitionMois[cle] ?? 0) + 1;
      }
    }

    // Répartition par statut
    _repartitionStatut = {};
    for (var archive in _archives) {
      final statut = archive['statut_validation'] ?? 'Inconnu';
      _repartitionStatut[statut] = (_repartitionStatut[statut] ?? 0) + 1;
    }

    // Répartition par sexe
    _repartitionSexe = {};
    for (var archive in _archives) {
      final sexe = archive['sexe_enfant'] ?? 'Non spécifié';
      _repartitionSexe[sexe] = (_repartitionSexe[sexe] ?? 0) + 1;
    }

    // Répartition par lieu
    _repartitionLieu = {};
    for (var archive in _archives) {
      final lieu = archive['lieu_naissance'] ?? 'Non spécifié';
      _repartitionLieu[lieu] = (_repartitionLieu[lieu] ?? 0) + 1;
    }

    // Répartition par heure de naissance
    _repartitionHeure = {};
    for (var archive in _archives) {
      final heure = archive['heure_naissance'] ?? 'Inconnue';
      _repartitionHeure[heure] = (_repartitionHeure[heure] ?? 0) + 1;
    }

    // Calcul des moyennes poids/taille
    final poidsValides = _archives
        .where((a) => a['poids_naissance'] != null && double.tryParse(a['poids_naissance'].toString()) != null)
        .map((a) => double.parse(a['poids_naissance'].toString()))
        .toList();

    final tailleValides = _archives
        .where((a) => a['taille_naissance'] != null && double.tryParse(a['taille_naissance'].toString()) != null)
        .map((a) => double.parse(a['taille_naissance'].toString()))
        .toList();

    _moyennePoids = poidsValides.isEmpty ? 0 : poidsValides.reduce((a, b) => a + b) / poidsValides.length;
    _moyenneTaille = tailleValides.isEmpty ? 0 : tailleValides.reduce((a, b) => a + b) / tailleValides.length;
  }

  Widget _buildKPICard(String titre, String valeur, String sousTitre, IconData icone, Color couleur) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [couleur.withOpacity(0.1), couleur.withOpacity(0.05)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: couleur.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icone, color: couleur, size: 20),
                ),
                const Spacer(),
                Text(
                  valeur,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: couleur,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              titre,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            Text(
              sousTitre,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGraphiqueNaissances() {
    final entries = _repartitionMois.entries.toList();
    if (entries.isNotEmpty) {
      entries.sort((a, b) {
        try {
          final dateA = DateFormat('MMM yyyy').parse(a.key);
          final dateB = DateFormat('MMM yyyy').parse(b.key);
          return dateA.compareTo(dateB);
        } catch (e) {
          return 0;
        }
      });
    }

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📈 ÉVOLUTION DES NAISSANCES',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final maxValue = entries.isNotEmpty 
                      ? entries.map((e) => e.value).reduce((a, b) => a > b ? a : b)
                      : 1;
                  final height = (entry.value / maxValue) * 150;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 30,
                          height: height,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Text(
                              entry.value.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: 60,
                          child: Text(
                            entry.key,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 10),
                            maxLines: 2,
                          ),
                        ),
                      ],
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

  Widget _buildGraphiqueRepartition(String titre, Map<String, int> data) {
    final total = data.values.fold(0, (a, b) => a + b);
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.purple,
      Colors.teal,
    ];

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titre,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              child: Row(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final percentage = total > 0 ? (entry.value / total * 100) : 0;
                        final color = colors[index % colors.length];

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                color: color,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              Text(
                                '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 100,
                    child: CustomPaint(
                      painter: _DonutChartPainter(data: data, colors: colors),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableauIndicateurs() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📊 INDICATEURS DE PERFORMANCE',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                  ),
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Indicateur', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Valeur', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Unité', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                _buildLigneTableau('Taux de validation', '${_totalNaissances > 0 ? (_totalActesValides / _totalNaissances * 100).toStringAsFixed(1) : '0'}', '%'),
                _buildLigneTableau('Naissances mensuelles moyennes', (_naissancesCeMois).toString(), 'naissances/mois'),
                _buildLigneTableau('Poids moyen à la naissance', _moyennePoids.toStringAsFixed(2), 'kg'),
                _buildLigneTableau('Taille moyenne à la naissance', _moyenneTaille.toStringAsFixed(1), 'cm'),
                _buildLigneTableau('Ratio garçons/filles', _calculerRatioSexe(), 'ratio'),
                _buildLigneTableau('Taux de croissance mensuel', _calculerTauxCroissance(), '%'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  TableRow _buildLigneTableau(String indicateur, String valeur, String unite) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(indicateur),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(valeur, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(unite),
        ),
      ],
    );
  }

  String _calculerRatioSexe() {
    final garcons = _repartitionSexe['M'] ?? 0;
    final filles = _repartitionSexe['F'] ?? 0;
    if (filles == 0) return garcons > 0 ? '∞' : '0';
    return (garcons / filles).toStringAsFixed(2);
  }

  String _calculerTauxCroissance() {
    if (_repartitionMois.length < 2) return '0';
    final entries = _repartitionMois.entries.toList();
    
    try {
      entries.sort((a, b) {
        final dateA = DateFormat('MMM yyyy').parse(a.key);
        final dateB = DateFormat('MMM yyyy').parse(b.key);
        return dateA.compareTo(dateB);
      });
    } catch (e) {
      return '0';
    }
    
    final dernierMois = entries.last.value;
    final avantDernierMois = entries[entries.length - 2].value;
    
    if (avantDernierMois == 0) return dernierMois > 0 ? '100' : '0';
    
    final taux = ((dernierMois - avantDernierMois) / avantDernierMois * 100);
    return taux.toStringAsFixed(1);
  }

  Widget _buildTendances() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📈 TENDANCES ET ANALYSES',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            _buildTendanceItem(
              'Heure de pointe des naissances',
              _trouverHeurePointe(),
              Icons.access_time,
              Colors.blue,
            ),
            _buildTendanceItem(
              'Lieu le plus fréquent',
              _trouverLieuPlusFrequent(),
              Icons.location_on,
              Colors.green,
            ),
            _buildTendanceItem(
              'Mois record',
              _trouverMoisRecord(),
              Icons.leaderboard,
              Colors.orange,
            ),
            _buildTendanceItem(
              'Taux de complétion des dossiers',
              '${_calculerTauxCompletion()}%',
              Icons.checklist,
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTendanceItem(String titre, String valeur, IconData icone, Color couleur) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: couleur.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icone, color: couleur, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              titre,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            valeur,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: couleur,
            ),
          ),
        ],
      ),
    );
  }

  String _trouverHeurePointe() {
    if (_repartitionHeure.isEmpty) return 'Non disponible';
    final heurePointe = _repartitionHeure.entries.reduce((a, b) => a.value > b.value ? a : b);
    return '${heurePointe.key} (${heurePointe.value} naissances)';
  }

  String _trouverLieuPlusFrequent() {
    if (_repartitionLieu.isEmpty) return 'Non disponible';
    final lieuFrequent = _repartitionLieu.entries.reduce((a, b) => a.value > b.value ? a : b);
    return '${lieuFrequent.key} (${lieuFrequent.value} naissances)';
  }

  String _trouverMoisRecord() {
    if (_repartitionMois.isEmpty) return 'Non disponible';
    final moisRecord = _repartitionMois.entries.reduce((a, b) => a.value > b.value ? a : b);
    return '${moisRecord.key} (${moisRecord.value} naissances)';
  }

  double _calculerTauxCompletion() {
    if (_archives.isEmpty) return 0;
    
    int dossiersComplets = 0;
    for (var archive in _archives) {
      final champsObligatoires = [
        archive['nom_enfant'],
        archive['date_naissance'],
        archive['lieu_naissance'],
        archive['sexe_enfant'],
      ];
      
      if (champsObligatoires.every((champ) => champ != null && champ.toString().isNotEmpty)) {
        dossiersComplets++;
      }
    }
    
    return (dossiersComplets / _archives.length * 100);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📊 TABLEAU DE BORD STATISTIQUE"),
        backgroundColor: Colors.blue.shade800,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _chargerDonnees,
            tooltip: 'Actualiser les données',
          ),
        ],
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // KPI Principaux
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: MediaQuery.of(context).size.width > 800 ? 4 : 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildKPICard(
                        'Naissances Total',
                        _totalNaissances.toString(),
                        'Depuis le début',
                        Icons.child_care,
                        Colors.blue,
                      ),
                      _buildKPICard(
                        'Actes Validés',
                        _totalActesValides.toString(),
                        'Documents officiels',
                        Icons.verified,
                        Colors.green,
                      ),
                      _buildKPICard(
                        'Naissances Ce Mois',
                        _naissancesCeMois.toString(),
                        'Mois en cours',
                        Icons.trending_up,
                        Colors.orange,
                      ),
                      _buildKPICard(
                        'Naissances Cette Semaine',
                        _naissancesSemaine.toString(),
                        '7 derniers jours',
                        Icons.calendar_today,
                        Colors.purple,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Graphiques
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth > 1000) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildGraphiqueNaissances()),
                            const SizedBox(width: 16),
                            Expanded(child: _buildGraphiqueRepartition('📋 RÉPARTITION PAR STATUT', _repartitionStatut)),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildGraphiqueNaissances(),
                            const SizedBox(height: 16),
                            _buildGraphiqueRepartition('📋 RÉPARTITION PAR STATUT', _repartitionStatut),
                          ],
                        );
                      }
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Deuxième ligne de graphiques
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth > 1000) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildGraphiqueRepartition('👶 RÉPARTITION PAR SEXE', _repartitionSexe)),
                            const SizedBox(width: 16),
                            Expanded(child: _buildTableauIndicateurs()),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildGraphiqueRepartition('👶 RÉPARTITION PAR SEXE', _repartitionSexe),
                            const SizedBox(height: 16),
                            _buildTableauIndicateurs(),
                          ],
                        );
                      }
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Tendances et analyses
                  _buildTendances(),
                  
                  const SizedBox(height: 24),
                  
                  // Pied de page informatif
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue.shade700),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Données mises à jour le ${DateFormat('dd/MM/yyyy à HH:mm').format(DateTime.now())} • ${_archives.length} enregistrements analysés',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final Map<String, int> data;
  final List<Color> colors;

  _DonutChartPainter({required this.data, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.values.fold(0, (a, b) => a + b);
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -90 * (3.141592653589793 / 180);

    int index = 0;
    for (final entry in data.entries) {
      final sweepAngle = (entry.value / total) * 360 * (3.141592653589793 / 180);
      final paint = Paint()
        ..color = colors[index % colors.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
      
      startAngle += sweepAngle;
      index++;
    }

    // Dessiner le trou central
    final holePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.6, holePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}