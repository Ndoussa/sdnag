/*import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDBHelper {
  static Database? _db;

  /// 💾 Accès à l'instance SQLite locale
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  /// 🏗️ Création de la base à l'initialisation de l'application
  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'hopital.db');

    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      // 📍 Localités géographiques hiérarchisées
      await db.execute('''
        CREATE TABLE IF NOT EXISTS localites (
          id_localite TEXT PRIMARY KEY,
          nom TEXT NOT NULL,
          type TEXT CHECK(type IN ('region', 'departement', 'arrondissement')),
          id_parent TEXT REFERENCES localites(id_localite)
        );
      ''');

      // 🏥 Institutions sanitaires (authentifiables par code)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS institutions (
          id_institution TEXT PRIMARY KEY,
          nom TEXT NOT NULL,
          code_authentification TEXT UNIQUE NOT NULL,
          type TEXT CHECK(type IN ('hopital', 'clinique', 'cscom')),
          id_localite TEXT REFERENCES localites(id_localite),
          statut_validation TEXT CHECK(statut_validation IN ('en_attente', 'validee', 'rejettee')) DEFAULT 'validee'
        );
      ''');

      // 👶 Déclarations de naissance
      await db.execute('''
        CREATE TABLE IF NOT EXISTS naissances (
          id_naissance TEXT PRIMARY KEY,
          nom_enfant TEXT,
          prenom_enfant TEXT,
          sexe TEXT CHECK(sexe IN ('M', 'F')),
          date_naissance TEXT,
          heure_naissance TEXT,
          lieu_naissance TEXT,
          nom_mere TEXT,
          nom_pere TEXT,
          id_institution TEXT REFERENCES institutions(id_institution),
          est_decede INTEGER DEFAULT 0
        );
      ''');

      // 📄 Actes générés automatiquement par trigger
      await db.execute('''
        CREATE TABLE IF NOT EXISTS actes_naissance (
          id_acte TEXT PRIMARY KEY,
          id_naissance TEXT UNIQUE REFERENCES naissances(id_naissance),
          statut_validation TEXT CHECK(statut_validation IN ('provisoire', 'valide', 'rejete')) DEFAULT 'provisoire',
          date_signature TEXT,
          signature_officielle BLOB,
          hash_certification TEXT
        );
      ''');

      // ⚰️ Déclarations de décès
      await db.execute('''
        CREATE TABLE IF NOT EXISTS deces (
          id_deces TEXT PRIMARY KEY,
          id_naissance TEXT REFERENCES naissances(id_naissance),
          date_deces TEXT,
          lieu_deces TEXT,
          cause TEXT
        );
      ''');

      // 📦 Journal d’export (.ndx ou autres)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS export_log (
          id_export TEXT PRIMARY KEY,
          date_export TEXT,
          type_export TEXT CHECK(type_export IN ('usb', 'reseau')),
          fichier_nom TEXT,
          total_enregistrements INTEGER
        );
      ''');

      // 🧠 Trigger de génération automatique d’un acte dès qu’une naissance est ajoutée
      await db.execute('''
        CREATE TRIGGER IF NOT EXISTS create_acte_on_naissance
        AFTER INSERT ON naissances
        BEGIN
          INSERT INTO actes_naissance (id_acte, id_naissance)
          VALUES ('ACTE-' || NEW.id_naissance, NEW.id_naissance);
        END;
      ''');

      // 🔍 Vue logique pour authentification (institution validée seulement)
      await db.execute('''
        CREATE VIEW IF NOT EXISTS vue_institutions_valides AS
        SELECT id_institution, nom, code_authentification
        FROM institutions
        WHERE statut_validation = 'validee';
      ''');
    });
  }

  // 🔐 Authentification (appelée depuis AuthService)
  static Future<bool> verifierAuthentification(String code) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT * FROM vue_institutions_valides WHERE code_authentification = ?',
      [code],
    );
    return result.isNotEmpty;
  }

  // 👶 Ajouter une naissance → le trigger s'occupe de créer l’acte
  static Future<void> ajouterNaissance(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('naissances', data);
  }

  // 📋 Obtenir la liste des naissances (affichage dans ListView)
  static Future<List<Map<String, dynamic>>> getNaissances() async {
    final db = await database;
    return await db.query('naissances', orderBy: 'date_naissance DESC');
  }

  // 📄 Lire les actes générés automatiquement (via trigger)
  static Future<List<Map<String, dynamic>>> getActesNaissance() async {
    final db = await database;
    return await db.query('actes_naissance', orderBy: 'id_acte DESC');
  }

  // ⚰️ Enregistrer un décès (et marquer naissance comme décédée)
  static Future<void> enregistrerDeces(Map<String, dynamic> data) async {
    final db = await database;

    // Met à jour l’état de l’enfant
    await db.update('naissances', {'est_decede': 1},
      where: 'id_naissance = ?',
      whereArgs: [data['id_naissance']]);

    // Insère le décès
    await db.insert('deces', data);
  }
}*/
