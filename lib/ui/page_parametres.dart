import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PageParametres extends StatefulWidget {
  const PageParametres({super.key});

  @override
  State<PageParametres> createState() => _PageParametresState();
}

class _PageParametresState extends State<PageParametres> {
  bool _notifications = true;
  bool _sauvegardeAuto = true;
  bool _modeSombre = false;
  String _langue = 'Français';
  String _formatDate = 'dd/MM/yyyy';
  int _taillePolice = 16;
  int _delaiSauvegarde = 30;

  final List<String> _langues = ['Français', 'English', 'Español'];
  final List<String> _formatsDate = ['dd/MM/yyyy', 'MM/dd/yyyy', 'yyyy-MM-dd'];
  final List<int> _delaisSauvegarde = [15, 30, 60, 120];

  void _reinitialiserParametres() {
    setState(() {
      _notifications = true;
      _sauvegardeAuto = true;
      _modeSombre = false;
      _langue = 'Français';
      _formatDate = 'dd/MM/yyyy';
      _taillePolice = 16;
      _delaiSauvegarde = 30;
    });
    _afficherMessage('Paramètres réinitialisés avec succès');
  }

  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade700,
      ),
    );
  }

  Widget _buildSection(String titre, List<Widget> enfants) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titre,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            ...enfants,
          ],
        ),
      ),
    );
  }

  Widget _buildSwitch(String titre, String description, bool valeur, Function(bool) onChanged) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titre,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: valeur,
          onChanged: onChanged,
          activeColor: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildDropdown(String titre, String description, String valeur, List<String> options, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titre,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: valeur,
            isExpanded: true,
            underline: const SizedBox(),
            items: options.map((String option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildSlider(String titre, String description, double valeur, double min, double max, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titre,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: valeur,
                min: min,
                max: max,
                divisions: (max - min).toInt(),
                label: valeur.toInt().toString(),
                onChanged: onChanged,
                activeColor: Colors.blue,
              ),
            ),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  valeur.toInt().toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("⚙️ Paramètres Système"),
        backgroundColor: Colors.blue.shade800,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            onPressed: _reinitialiserParametres,
            tooltip: 'Réinitialiser les paramètres',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // En-tête informatif
            Card(
              elevation: 2,
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.settings, color: Colors.blue, size: 40),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Configuration du Système",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            "Personnalisez l'application selon vos besoins",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Section Interface Utilisateur
            _buildSection('🎨 INTERFACE UTILISATEUR', [
              _buildSwitch(
                'Mode Sombre',
                'Activer l\'apparence sombre de l\'application',
                _modeSombre,
                (value) => setState(() => _modeSombre = value),
              ),
              const SizedBox(height: 16),
              _buildSlider(
                'Taille de Police',
                'Ajustez la taille du texte pour un meilleur confort de lecture',
                _taillePolice.toDouble(),
                12,
                24,
                (value) => setState(() => _taillePolice = value.toInt()),
              ),
            ]),

            // Section Notifications
            _buildSection('🔔 NOTIFICATIONS', [
              _buildSwitch(
                'Notifications Push',
                'Recevoir des notifications importantes en temps réel',
                _notifications,
                (value) => setState(() => _notifications = value),
              ),
            ]),

            // Section Données
            _buildSection('💾 GESTION DES DONNÉES', [
              _buildSwitch(
                'Sauvegarde Automatique',
                'Sauvegarder automatiquement les données périodiquement',
                _sauvegardeAuto,
                (value) => setState(() => _sauvegardeAuto = value),
              ),
              const SizedBox(height: 16),
              _buildDropdown(
                'Délai de Sauvegarde',
                'Fréquence de sauvegarde automatique des données',
                '${_delaiSauvegarde} minutes', // CORRECTION ICI : ${_delaiSauvegarde}
                _delaisSauvegarde.map((e) => '$e minutes').toList(),
                (value) {
                  if (value != null) {
                    setState(() => _delaiSauvegarde = int.parse(value.split(' ')[0]));
                  }
                },
              ),
            ]),

            // Section Préférences
            _buildSection('🌐 PRÉFÉRENCES', [
              _buildDropdown(
                'Langue',
                'Langue de l\'interface utilisateur',
                _langue,
                _langues,
                (value) => setState(() => _langue = value!),
              ),
              const SizedBox(height: 16),
              _buildDropdown(
                'Format de Date',
                'Format d\'affichage des dates dans l\'application',
                _formatDate,
                _formatsDate,
                (value) => setState(() => _formatDate = value!),
              ),
            ]),

            // Section Sécurité
            _buildSection('🔒 SÉCURITÉ', [
              ListTile(
                leading: const Icon(Icons.lock, color: Colors.blue),
                title: const Text(
                  'Changer le Mot de Passe',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Mettre à jour votre mot de passe de connexion'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _afficherMessage('Fonctionnalité à venir'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.fingerprint, color: Colors.blue),
                title: const Text(
                  'Authentification Biométrique',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Utiliser l\'empreinte digitale ou la reconnaissance faciale'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _afficherMessage('Fonctionnalité à venir'),
              ),
            ]),

            // Section Maintenance
            _buildSection('🛠️ MAINTENANCE', [
              ListTile(
                leading: const Icon(Icons.storage, color: Colors.orange),
                title: const Text(
                  'Nettoyage des Données',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Optimiser l\'espace de stockage de l\'application'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _afficherMessage('Nettoyage démarré...'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.backup, color: Colors.green),
                title: const Text(
                  'Sauvegarde Manuelne',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Créer une sauvegarde complète des données'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _afficherMessage('Sauvegarde en cours...'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.update, color: Colors.purple),
                title: const Text(
                  'Vérifier les Mises à Jour',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Rechercher les nouvelles versions de l\'application'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _afficherMessage('Recherche de mises à jour...'),
              ),
            ]),

            // Section Informations
            _buildSection('ℹ️ INFORMATIONS', [
              ListTile(
                leading: const Icon(Icons.info, color: Colors.blue),
                title: const Text('Version de l\'Application'),
                subtitle: const Text('2.0.1'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.date_range, color: Colors.blue),
                title: const Text('Dernière Mise à Jour'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(DateTime.now())),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.storage, color: Colors.blue),
                title: const Text('Espace Utilisé'),
                subtitle: const Text('245.6 MB / 1 GB'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.medical_services, color: Colors.blue),
                title: const Text('Hôpital Central de Soa'),
                subtitle: const Text('Service de Gestion des Naissances'),
              ),
            ]),

            // Boutons d'action
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.restore),
                      label: const Text('Réinitialiser'),
                      onPressed: _reinitialiserParametres,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text('Sauvegarder'),
                      onPressed: () => _afficherMessage('Paramètres sauvegardés avec succès'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Pied de page
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Column(
                children: [
                  Text(
                    'Hôpital Central de Soa',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Système de Gestion des Naissances - Version 2.0.1',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4),
                  Text(
                    '© 2025 Tous droits réservés',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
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