import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/local_db_helper_web.dart';
import '../export/pdf_export.dart';
import '../export/json_export.dart';

class PageArchives extends StatefulWidget {
  const PageArchives({super.key});

  @override
  State<PageArchives> createState() => _PageArchivesState();
}

class _PageArchivesState extends State<PageArchives> {
  List<Map<String, dynamic>> _toutesArchives = [];
  List<Map<String, dynamic>> _archivesFiltrees = [];
  bool _chargement = true;
  bool _vueTableau = true;
  String _rechercheTexte = '';
  DateTime? _dateDebut;
  DateTime? _dateFin;
  String _filtreStatut = 'Tous';
  String _triChamp = 'date_naissance';
  bool _triAscendant = false;

  final TextEditingController _dateDebutController = TextEditingController();
  final TextEditingController _dateFinController = TextEditingController();

  final List<String> _statuts = ['Tous', 'Validé', 'En attente', 'Rejeté'];
  final List<String> _colonnesTri = [
    'date_naissance',
    'nom_enfant',
    'lieu_naissance',
    'date_creation'
  ];

  @override
  void initState() {
    super.initState();
    _chargerArchives();
  }

  Future<void> _chargerArchives() async {
    try {
      final raw = await LocalDBHelperWeb.getActesNaissance();
      final archives = raw
          .where((e) => e.value is Map)
          .map((e) => Map<String, dynamic>.from(e.value as Map))
          .toList();

      // Ajouter une date de création si elle n'existe pas
      for (var archive in archives) {
        archive['date_creation'] ??= DateTime.now().toIso8601String();
      }

      setState(() {
        _toutesArchives = archives;
        _archivesFiltrees = archives;
        _chargement = false;
      });
      _appliquerTri();
    } catch (e) {
      setState(() {
        _chargement = false;
      });
    }
  }

  void _appliquerFiltres() {
    List<Map<String, dynamic>> resultats = _toutesArchives;

    // Filtre par texte de recherche
    if (_rechercheTexte.isNotEmpty) {
      final texte = _rechercheTexte.toLowerCase();
      resultats = resultats.where((archive) {
        final nom = (archive['nom_enfant'] ?? '').toString().toLowerCase();
        final prenom = (archive['prenom_enfant'] ?? '').toString().toLowerCase();
        final lieu = (archive['lieu_naissance'] ?? '').toString().toLowerCase();
        final nomPere = (archive['nom_pere'] ?? '').toString().toLowerCase();
        final nomMere = (archive['nom_mere'] ?? '').toString().toLowerCase();
        
        return nom.contains(texte) ||
            prenom.contains(texte) ||
            lieu.contains(texte) ||
            nomPere.contains(texte) ||
            nomMere.contains(texte);
      }).toList();
    }

    // Filtre par date
    if (_dateDebut != null) {
      resultats = resultats.where((archive) {
        final date = DateTime.tryParse(archive['date_naissance'] ?? '');
        return date != null && date.isAfter(_dateDebut!);
      }).toList();
    }

    if (_dateFin != null) {
      resultats = resultats.where((archive) {
        final date = DateTime.tryParse(archive['date_naissance'] ?? '');
        return date != null && date.isBefore(_dateFin!.add(const Duration(days: 1)));
      }).toList();
    }

    // Filtre par statut
    if (_filtreStatut != 'Tous') {
      resultats = resultats.where((archive) {
        return archive['statut_validation'] == _filtreStatut;
      }).toList();
    }

    setState(() {
      _archivesFiltrees = resultats;
    });
    _appliquerTri();
  }

  void _appliquerTri() {
    _archivesFiltrees.sort((a, b) {
      var aValue = a[_triChamp];
      var bValue = b[_triChamp];

      // Gestion des valeurs nulles
      if (aValue == null) return _triAscendant ? 1 : -1;
      if (bValue == null) return _triAscendant ? -1 : 1;

      // Conversion des dates
      if (_triChamp == 'date_naissance' || _triChamp == 'date_creation') {
        final aDate = DateTime.tryParse(aValue);
        final bDate = DateTime.tryParse(bValue);
        if (aDate != null && bDate != null) {
          return _triAscendant ? aDate.compareTo(bDate) : bDate.compareTo(aDate);
        }
      }

      // Tri texte
      final comparison = aValue.toString().compareTo(bValue.toString());
      return _triAscendant ? comparison : -comparison;
    });
  }

  void _changerTri(String champ) {
    setState(() {
      if (_triChamp == champ) {
        _triAscendant = !_triAscendant;
      } else {
        _triChamp = champ;
        _triAscendant = true;
      }
    });
    _appliquerTri();
  }

  Future<void> _exporterPDF() async {
    try {
      await PDFExport.exporterArchives(context, _archivesFiltrees);
      _afficherMessage('Export PDF réussi: ${_archivesFiltrees.length} archives');
    } catch (e) {
      _afficherMessage('Erreur lors de l\'export PDF: $e');
    }
  }

  Future<void> _exporterJSON() async {
    try {
      NDXExport.exporterNDX(_archivesFiltrees);
      _afficherMessage('Export JSON réussi: ${_archivesFiltrees.length} archives');
    } catch (e) {
      _afficherMessage('Erreur lors de l\'export JSON: $e');
    }
  }

  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue.shade700,
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _dateDebut = picked;
          _dateDebutController.text = DateFormat('dd/MM/yyyy').format(picked);
        } else {
          _dateFin = picked;
          _dateFinController.text = DateFormat('dd/MM/yyyy').format(picked);
        }
      });
      _appliquerFiltres();
    }
  }

  Widget _buildEnTeteFiltres() {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Barre de recherche
            TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher par nom, lieu, parents...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.blue.shade50,
              ),
              onChanged: (value) {
                setState(() {
                  _rechercheTexte = value;
                });
                _appliquerFiltres();
              },
            ),
            const SizedBox(height: 16),

            // Filtres avancés - version responsive
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 800) {
                  return _buildFiltresDesktop();
                } else {
                  return _buildFiltresMobile();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltresDesktop() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _dateDebutController,
            decoration: InputDecoration(
              labelText: 'Date de début',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () => _selectDate(context, true),
              ),
            ),
            readOnly: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _dateFinController,
            decoration: InputDecoration(
              labelText: 'Date de fin',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () => _selectDate(context, false),
              ),
            ),
            readOnly: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            value: _filtreStatut,
            decoration: InputDecoration(
              labelText: 'Statut',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _statuts.map((statut) {
              return DropdownMenuItem(
                value: statut,
                child: Text(statut),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _filtreStatut = value!;
              });
              _appliquerFiltres();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFiltresMobile() {
    return Column(
      children: [
        TextFormField(
          controller: _dateDebutController,
          decoration: InputDecoration(
            labelText: 'Date de début',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () => _selectDate(context, true),
            ),
          ),
          readOnly: true,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _dateFinController,
          decoration: InputDecoration(
            labelText: 'Date de fin',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () => _selectDate(context, false),
            ),
          ),
          readOnly: true,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _filtreStatut,
          decoration: InputDecoration(
            labelText: 'Statut',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          items: _statuts.map((statut) {
            return DropdownMenuItem(
              value: statut,
              child: Text(statut),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _filtreStatut = value!;
            });
            _appliquerFiltres();
          },
        ),
      ],
    );
  }

  Widget _buildEnteteColonne(String titre, String champ) {
    final estTriActif = _triChamp == champ;
    return InkWell(
      onTap: () => _changerTri(champ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          border: Border.all(color: Colors.blue.shade100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              titre,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 8),
            if (estTriActif)
              Icon(
                _triAscendant ? Icons.arrow_upward : Icons.arrow_downward,
                size: 16,
                color: Colors.blue,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableauArchives() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth > 1000;
        
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.blue.shade50),
              columns: [
                DataColumn(
                  label: _buildEnteteColonne('Enfant', 'nom_enfant'),
                ),
                DataColumn(
                  label: _buildEnteteColonne('Date Naissance', 'date_naissance'),
                ),
                if (isLargeScreen) DataColumn(
                  label: _buildEnteteColonne('Lieu', 'lieu_naissance'),
                ),
                if (isLargeScreen) DataColumn(
                  label: _buildEnteteColonne('Parents', 'nom_pere'),
                ),
                DataColumn(
                  label: _buildEnteteColonne('Statut', 'statut_validation'),
                ),
                if (isLargeScreen) DataColumn(
                  label: _buildEnteteColonne('Date Création', 'date_creation'),
                ),
                const DataColumn(label: Text('Actions')),
              ],
              rows: _archivesFiltrees.map((archive) {
                return DataRow(
                  cells: [
                    DataCell(Text('${archive['nom_enfant']} ${archive['prenom_enfant'] ?? ''}')),
                    DataCell(Text(_formaterDate(archive['date_naissance']))),
                    if (isLargeScreen) DataCell(Text(archive['lieu_naissance']?.toString() ?? '—')),
                    if (isLargeScreen) DataCell(Text('${archive['prenom_pere'] ?? ''} ${archive['nom_pere'] ?? ''}')),
                    DataCell(
                      Chip(
                        label: Text(
                          archive['statut_validation']?.toString() ?? 'Inconnu',
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                        backgroundColor: _getCouleurStatut(archive['statut_validation']),
                      ),
                    ),
                    if (isLargeScreen) DataCell(Text(_formaterDate(archive['date_creation']))),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.visibility, size: 18),
                            onPressed: () => _afficherDetails(archive),
                            color: Colors.blue,
                          ),
                          IconButton(
                            icon: const Icon(Icons.print, size: 18),
                            onPressed: () => _imprimerArchive(archive),
                            color: Colors.green,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVueCartes() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1200 ? 4 : 
                              constraints.maxWidth > 800 ? 3 : 
                              constraints.maxWidth > 600 ? 2 : 1;
        
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.4,
          ),
          itemCount: _archivesFiltrees.length,
          itemBuilder: (context, index) {
            final archive = _archivesFiltrees[index];
            return Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: _getCouleurStatut(archive['statut_validation']),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                        const Spacer(),
                        Chip(
                          label: Text(
                            archive['statut_validation']?.toString() ?? 'Inconnu',
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                          ),
                          backgroundColor: _getCouleurStatut(archive['statut_validation']),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${archive['nom_enfant']} ${archive['prenom_enfant'] ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Né(e) le ${_formaterDate(archive['date_naissance'])}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      'À ${archive['lieu_naissance']}',
                      style: const TextStyle(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.visibility, size: 16),
                          onPressed: () => _afficherDetails(archive),
                          color: Colors.blue,
                        ),
                        IconButton(
                          icon: const Icon(Icons.print, size: 16),
                          onPressed: () => _imprimerArchive(archive),
                          color: Colors.green,
                        ),
                        const Spacer(),
                        Text(
                          _formaterDate(archive['date_creation']),
                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getCouleurStatut(String? statut) {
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

  String _formaterDate(String? dateISO) {
    if (dateISO == null) return '—';
    final date = DateTime.tryParse(dateISO);
    return date != null ? DateFormat('dd/MM/yyyy').format(date) : '—';
  }

  void _afficherDetails(Map<String, dynamic> archive) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Détails de l\'archive'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailItem('Nom enfant', '${archive['nom_enfant']} ${archive['prenom_enfant'] ?? ''}'),
              _buildDetailItem('Date naissance', _formaterDate(archive['date_naissance'])),
              _buildDetailItem('Heure naissance', archive['heure_naissance']?.toString() ?? '—'),
              _buildDetailItem('Lieu naissance', archive['lieu_naissance']?.toString() ?? '—'),
              _buildDetailItem('Sexe', archive['sexe_enfant']?.toString() ?? '—'),
              _buildDetailItem('Père', '${archive['prenom_pere'] ?? ''} ${archive['nom_pere'] ?? ''}'),
              _buildDetailItem('Mère', '${archive['prenom_mere'] ?? ''} ${archive['nom_mere'] ?? ''}'),
              _buildDetailItem('Poids', '${archive['poids_naissance'] ?? '—'} kg'),
              _buildDetailItem('Taille', '${archive['taille_naissance'] ?? '—'} cm'),
              _buildDetailItem('Statut', archive['statut_validation']?.toString() ?? '—'),
              _buildDetailItem('Date création', _formaterDate(archive['date_creation'])),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _imprimerArchive(Map<String, dynamic> archive) async {
    try {
      await PDFExport.exporterActeSeul(context, archive);
      _afficherMessage('Impression PDF générée');
    } catch (e) {
      _afficherMessage('Erreur lors de l\'impression: $e');
    }
  }

  void _reinitialiserFiltres() {
    setState(() {
      _rechercheTexte = '';
      _dateDebut = null;
      _dateFin = null;
      _dateDebutController.clear();
      _dateFinController.clear();
      _filtreStatut = 'Tous';
      _archivesFiltrees = _toutesArchives;
    });
    _appliquerTri();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📁 Système d'Archivage Numérique"),
        backgroundColor: Colors.blue.shade800,
        elevation: 4,
        actions: [
          // Bouton changement de vue
          IconButton(
            icon: Icon(_vueTableau ? Icons.grid_view : Icons.table_chart),
            onPressed: () {
              setState(() {
                _vueTableau = !_vueTableau;
              });
            },
            tooltip: _vueTableau ? 'Vue cartes' : 'Vue tableau',
          ),
          // Export PDF
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _exporterPDF,
            tooltip: 'Exporter en PDF',
          ),
          // Export JSON
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exporterJSON,
            tooltip: 'Exporter en JSON',
          ),
          // Réinitialiser les filtres
          IconButton(
            icon: const Icon(Icons.filter_alt_off),
            onPressed: _reinitialiserFiltres,
            tooltip: 'Réinitialiser les filtres',
          ),
          // Actualiser
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _chargerArchives,
            tooltip: 'Actualiser les archives',
          ),
        ],
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // En-tête avec statistiques
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.blue.shade50,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth > 600) {
                        return Row(
                          children: [
                            _buildStatistique('Total', _toutesArchives.length, Icons.archive),
                            const SizedBox(width: 16),
                            _buildStatistique('Filtrés', _archivesFiltrees.length, Icons.filter_list),
                            const SizedBox(width: 16),
                            _buildStatistique(
                              'Validés',
                              _toutesArchives.where((a) => a['statut_validation'] == 'Validé').length,
                              Icons.verified,
                              Colors.green,
                            ),
                            const Spacer(),
                            Text(
                              'Dernière mise à jour: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStatistique('Total', _toutesArchives.length, Icons.archive),
                                _buildStatistique('Filtrés', _archivesFiltrees.length, Icons.filter_list),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStatistique(
                                  'Validés',
                                  _toutesArchives.where((a) => a['statut_validation'] == 'Validé').length,
                                  Icons.verified,
                                  Colors.green,
                                ),
                              ],
                            ),
                          ],
                        );
                      }
                    },
                  ),
                ),
                // Filtres
                _buildEnTeteFiltres(),
                // Contenu
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _archivesFiltrees.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'Aucune archive trouvée',
                                  style: TextStyle(fontSize: 16, color: Colors.grey),
                                ),
                                Text(
                                  'Ajustez vos critères de recherche',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        : _vueTableau ? _buildTableauArchives() : _buildVueCartes(),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatistique(String titre, int valeur, IconData icone, [Color? couleur]) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 16, color: couleur ?? Colors.blue),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                valeur.toString(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: couleur ?? Colors.blue,
                ),
              ),
              Text(
                titre,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}