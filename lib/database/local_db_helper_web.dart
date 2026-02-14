// lib/database/local_db_helper_web.dart
// Sembast Web — stockage navigateur, cohérent avec le modèle hospitalier (Draft)

// ignore: unnecessary_import
import 'package:sembast/sembast.dart';
import 'package:sembast_web/sembast_web.dart';

class LocalDBHelperWeb {
  static final _dbName = 'hopital_web.db';
  static late Database _db;

  // Stores = tables
  static final _institutionStore = intMapStoreFactory.store('institutions');
  static final _naissancesStore = intMapStoreFactory.store('naissances');
  static final _actesStore = intMapStoreFactory.store('actes_naissance');
  static final _decesStore = intMapStoreFactory.store('deces');

  // Initialisation
  static Future<void> init() async {
    _db = await databaseFactoryWeb.openDatabase(_dbName);

    // Seed institution (facultatif)
    final exists = await _institutionStore.find(_db);
    if (exists.isEmpty) {
      await _institutionStore.add(_db, {
        'id_institution': 'HOP2025CM',
        'nom': 'Hôpital Central Web',
        'code_authentification': 'AZERTY123',
        'statut_validation': 'validee',
      });
    }
  }

  // Vérifie code d’authentification institution
  static Future<bool> verifierAuthentification(String code) async {
    final result = await _institutionStore.findFirst(
      _db,
      finder: Finder(
        filter: Filter.and([
          Filter.equals('code_authentification', code),
          Filter.equals('statut_validation', 'validee'),
        ]),
      ),
    );
    return result != null;
  }

  // Ajoute une naissance (draft hospitalier) et génère un acte provisoire associé
  static Future<int> ajouterNaissance(Map<String, dynamic> data) async {
    // Normalisation minimale
    final safe = Map<String, dynamic>.from(data);

    // Sauvegarde naissance
    final recordRef = await _naissancesStore.add(_db, safe);
    // Génération d’un identifiant d’acte provisoire simple
    final idActeSimple = "ACTE-${recordRef.toString().padLeft(6, '0')}";

    // Acte provisoire aligné sur les champs du draft (sans officier)
    final acte = {
      'id_acte': idActeSimple,
      'id_naissance': recordRef,

      // Informations géographiques
      'region': safe['region'] ?? '',
      'departement': safe['departement'] ?? '',
      'arrondissement': safe['arrondissement'] ?? '',
      'aire_sante': safe['aire_sante'] ?? '',
      'formation_sanitaire': safe['formation_sanitaire'] ?? '',
      'ville_village_quartier': safe['ville_village_quartier'] ?? '',

      // Enfant
      'nom_enfant': safe['nom_enfant'] ?? '',
      'prenom_enfant': safe['prenom_enfant'] ?? '',
      'sexe': safe['sexe'] ?? '',
      'date_naissance': safe['date_naissance'] ?? '',
      'heure_naissance': safe['heure_naissance'] ?? '',
      'lieu_naissance': safe['lieu_naissance'] ?? '',
      'type_naissance': safe['type_naissance'] ?? '',
      'rang_naissance': safe['rang_naissance'] ?? 0,
      'poids_kg': safe['poids_kg'] ?? 0.0,
      'taille_cm': safe['taille_cm'] ?? 0.0,
      'assistant_naissance': safe['assistant_naissance'] ?? '',
      'autre_assistant': safe['autre_assistant'],

      // Mère
      'nom_mere': safe['nom_mere'] ?? '',
      'prenom_mere': safe['prenom_mere'] ?? '',
      'nom_jeune_fille': safe['nom_jeune_fille'],
      'date_naissance_mere': safe['date_naissance_mere'] ?? '',
      'lieu_naissance_mere': safe['lieu_naissance_mere'] ?? '',
      'domicile_mere': safe['domicile_mere'] ?? '',
      'duree_residence_mere': safe['duree_residence_mere'] ?? '',
      'profession_mere': safe['profession_mere'] ?? '',
      'telephone_mere': safe['telephone_mere'] ?? '',
      'situation_matrimoniale': safe['situation_matrimoniale'] ?? '',
      'niveau_scolaire_mere': safe['niveau_scolaire_mere'] ?? '',
      'autre_niveau_scolaire': safe['autre_niveau_scolaire'],
      'nationalite_mere': safe['nationalite_mere'] ?? '',
      'numero_cni_mere': safe['numero_cni_mere'] ?? '',
      'nombre_enfants_vivants': safe['nombre_enfants_vivants'] ?? 0,
      'nombre_deces_foetal': safe['nombre_deces_foetal'] ?? 0,
      'date_dernier_deces_enfant': safe['date_dernier_deces_enfant'],

      // Père
      'nom_pere': safe['nom_pere'] ?? '',
      'prenom_pere': safe['prenom_pere'] ?? '',
      'date_naissance_pere': safe['date_naissance_pere'] ?? '',
      'lieu_naissance_pere': safe['lieu_naissance_pere'] ?? '',
      'domicile_pere': safe['domicile_pere'] ?? '',
      'profession_pere': safe['profession_pere'] ?? '',
      'telephone_pere': safe['telephone_pere'] ?? '',
      'niveau_scolaire_pere': safe['niveau_scolaire_pere'] ?? '',
      'nationalite_pere': safe['nationalite_pere'] ?? '',
      'numero_cni_pere': safe['numero_cni_pere'] ?? '',

      // Déclarant
      'nom_declarant': safe['nom_declarant'] ?? '',
      'prenom_declarant': safe['prenom_declarant'] ?? '',
      'qualite_declarant': safe['qualite_declarant'] ?? '',
      'telephone_declarant': safe['telephone_declarant'] ?? '',

      // Signatures (paths + codes 6 caractères + dates ISO)
      'signature_parent_path': safe['signature_parent_path'] ?? '',
      'signature_code_parent': safe['signature_code_parent'],
      'date_signature_parent': safe['date_signature_parent'] ?? '',
      'signature_declarant_path': safe['signature_declarant_path'] ?? '',
      'signature_code_declarant': safe['signature_code_declarant'],
      'date_signature_declarant': safe['date_signature_declarant'] ?? '',

      // Métadonnées acte
      'reference_acte': safe['reference_acte'] ?? '', // vide à l’hôpital
      'statut_validation': safe['statut_validation'] ?? 'en_cours', // brouillon hospitalier
      'est_decede': safe['est_decede'] ?? 0, // flag optionnel
    };

    await _actesStore.add(_db, acte);
    return recordRef;
  }

  // Lire les naissances (tri par date_naissance décroissante si dispo)
  static Future<List<RecordSnapshot<int, Map<String, dynamic>>>> getNaissances() async {
    return _naissancesStore.find(
      _db,
      finder: Finder(sortOrders: [SortOrder('date_naissance', false)]),
    );
  }

  // Lire les actes de naissance (provisoires/finalisés)
  static Future<List<RecordSnapshot<int, Map<String, dynamic>>>> getActesNaissance() async {
    return _actesStore.find(
      _db,
      finder: Finder(sortOrders: [SortOrder('date_naissance', false)]),
    );
  }

  // Mettre à jour un acte via id_acte (modifs par officier ou corrections)
  static Future<void> mettreAJourActe(String idActe, Map<String, dynamic> newData) async {
    final finder = Finder(filter: Filter.equals('id_acte', idActe));
    final record = await _actesStore.findFirst(_db, finder: finder);
    if (record != null) {
      final current = Map<String, dynamic>.from(record.value);
      current.addAll(newData);
      await _actesStore.record(record.key).put(_db, current);
    }
  }

  // Enregistrer un décès lié à une naissance
  static Future<void> enregistrerDeces(Map<String, dynamic> data) async {
    // ajout décès
    await _decesStore.add(_db, {
      'id_naissance': data['id_naissance'],
      'date_deces': data['date_deces'],
      'heure_deces': data['heure_deces'] ?? '',
      'lieu_deces': data['lieu_deces'] ?? '',
      'cause': data['cause'] ?? '',
    });

    // marquer la naissance comme décédée (flag)
    // ignore: unused_local_variable
    final finderNaissance = Finder(filter: Filter.equals('id_naissance', data['id_naissance']));
    // Naissances sont indexées par clé, pas par champ; on cherche via actes pour flag est_decede
    final finderActe = Finder(filter: Filter.equals('id_naissance', data['id_naissance']));
    final actes = await _actesStore.find(_db, finder: finderActe);
    for (final a in actes) {
      await _actesStore.record(a.key).update(_db, {'est_decede': 1});
    }
  }

  // Liste des décès (tri par date décroissante)
  static Future<List<RecordSnapshot<int, Map<String, dynamic>>>> getDeces() async {
    return _decesStore.find(
      _db,
      finder: Finder(sortOrders: [SortOrder('date_deces', false)]),
    );
  }

  // Joindre décès + naissance pour un affichage complet
  static Future<List<Map<String, dynamic>>> getDecesComplet() async {
    final deces = await _decesStore.find(_db);
    final result = <Map<String, dynamic>>[];

    for (final record in deces) {
      final data = Map<String, dynamic>.from(record.value);
      final naissanceId = data['id_naissance'];

      // Récupération naissance via clé (dans notre design, id_naissance = key du record naissance)
      final naissanceMap = await _naissancesStore.record(naissanceId).get(_db);
      if (naissanceMap != null) {
        data.addAll(Map<String, dynamic>.from(naissanceMap));
      }

      // Récupération acte(s) pour enrichir (optionnel)
      final actes = await _actesStore.find(
        _db,
        finder: Finder(filter: Filter.equals('id_naissance', naissanceId)),
      );
      if (actes.isNotEmpty) {
        // On prend le plus récent (premier dans tri par défaut)
        data.addAll(Map<String, dynamic>.from(actes.first.value));
      }

      result.add(data);
    }

    return result;
  }
}
