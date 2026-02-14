// fichier: models/naissance_optimise_v2.dart
// Modèle Dart corrigé et amélioré : suppression des casts inutiles,
// structures if avec blocs, parsing safe, séparation draft/final,
// et champs prévus pour les codes de signature électronique 6-caractères.
//
// Notes:
// - Utiliser les helpers de parsing (_parseDateTime, _toInt, _toDouble, _safeStr)
// - Les fromMap utilisent ces helpers pour éviter casts directs.
// - validateBusinessRules utilise des blocs `{}` pour toutes les instructions if.
// - Champs de signature : les chemins/IDs des fichiers de signatures sont conservés,
//   et des champs signatureCode{Parent,Declarant,Officier} reçoivent les codes 6-caractères.

import 'dart:convert';

/// ===== ENUMS =====
enum Sexe { masculin, feminin }
enum TypeNaissance { simple, gemellaire, triple, multiple }
enum AssistantNaissance {
  medecin,
  sageFemme,
  infirmiere,
  accoucheuseTraditionnelle,
  aucune,
  autre
}
enum SituationMatrimoniale { celibataire, mariee, divorcee, veuve }
enum NiveauScolaire { primaire, secondaire, superieur, autre, sans }
enum QualiteDeclarant { pere, mere, personneEnCharge }

String _enumToStr(Object e) => e.toString().split('.').last;
T _enumFromStr<T>(String? v, List<T> values, T fallback) {
  if (v == null) {
    return fallback;
  }
  return values.firstWhere(
    (x) => _enumToStr(x as Object) == v,
    orElse: () => fallback,
  );
}

/// ===== SAFE PARSERS =====
DateTime? _parseDateTime(dynamic v) {
  if (v == null) return null;
  if (v is DateTime) return v;
  try {
    return DateTime.parse(v.toString());
  } catch (_) {
    return null;
  }
}

int _toInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? fallback;
}

double _toDouble(dynamic v, [double fallback = 0.0]) {
  if (v == null) return fallback;
  if (v is double) return v;
  if (v is num) return (v).toDouble();
  return double.tryParse(v.toString()) ?? fallback;
}

String _safeStr(dynamic v, [String fallback = '']) =>
    v == null ? fallback : v.toString();

bool _isValidSignatureCode(String? code) {
  if (code == null) return false;
  final regex = RegExp(r'^[A-Za-z0-9]{6}$');
  return regex.hasMatch(code);
}

/// ===== SECTION MODELS =====
class Enfant {
  final String nom;
  final String prenom;
  final DateTime dateNaissance;
  final String lieuNaissance;
  final Sexe sexe;
  final TypeNaissance typeNaissance;
  final int rangNaissance;
  final double poidsKg;
  final double tailleCm;
  final AssistantNaissance assistant;
  final String? autreAssistant;

  Enfant({
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    required this.lieuNaissance,
    required this.sexe,
    required this.typeNaissance,
    required this.rangNaissance,
    required this.poidsKg,
    required this.tailleCm,
    required this.assistant,
    this.autreAssistant,
  });

  Map<String, dynamic> toMap() => {
        'nom_enfant': nom,
        'prenom_enfant': prenom,
        'date_naissance': dateNaissance.toIso8601String(),
        'lieu_naissance': lieuNaissance,
        'sexe': _enumToStr(sexe),
        'type_naissance': _enumToStr(typeNaissance),
        'rang_naissance': rangNaissance,
        'poids_kg': poidsKg,
        'taille_cm': tailleCm,
        'assistant_naissance': _enumToStr(assistant),
        'autre_assistant': autreAssistant,
      };

  factory Enfant.fromMap(Map<String, dynamic> m) => Enfant(
        nom: _safeStr(m['nom_enfant']),
        prenom: _safeStr(m['prenom_enfant']),
        dateNaissance: _parseDateTime(m['date_naissance']) ?? DateTime.now(),
        lieuNaissance: _safeStr(m['lieu_naissance']),
        sexe: _enumFromStr(m['sexe'], Sexe.values, Sexe.masculin),
        typeNaissance:
            _enumFromStr(m['type_naissance'], TypeNaissance.values, TypeNaissance.simple),
        rangNaissance: _toInt(m['rang_naissance'], 1),
        poidsKg: _toDouble(m['poids_kg'], 0.0),
        tailleCm: _toDouble(m['taille_cm'], 0.0),
        assistant:
            _enumFromStr(m['assistant_naissance'], AssistantNaissance.values, AssistantNaissance.aucune),
        autreAssistant: m['autre_assistant'],
      );
}

class Mere {
  final String nom;
  final String prenom;
  final String? nomJeuneFille;
  final DateTime dateNaissance;
  final String lieuNaissance;
  final String domicile;
  final String dureeResidence;
  final String profession;
  final String telephone;
  final SituationMatrimoniale situation;
  final NiveauScolaire niveau;
  final String? autreNiveau;
  final String nationalite;
  final String numeroCni;
  final int nombreEnfantsVivants;
  final int nombreDecesFoetal;
  final DateTime? dateDernierDecesEnfant;

  Mere({
    required this.nom,
    required this.prenom,
    this.nomJeuneFille,
    required this.dateNaissance,
    required this.lieuNaissance,
    required this.domicile,
    required this.dureeResidence,
    required this.profession,
    required this.telephone,
    required this.situation,
    required this.niveau,
    this.autreNiveau,
    required this.nationalite,
    required this.numeroCni,
    required this.nombreEnfantsVivants,
    required this.nombreDecesFoetal,
    this.dateDernierDecesEnfant,
  });

  Map<String, dynamic> toMap() => {
        'nom_mere': nom,
        'prenom_mere': prenom,
        'nom_jeune_fille': nomJeuneFille,
        'date_naissance_mere': dateNaissance.toIso8601String(),
        'lieu_naissance_mere': lieuNaissance,
        'domicile_mere': domicile,
        'duree_residence_mere': dureeResidence,
        'profession_mere': profession,
        'telephone_mere': telephone,
        'situation_matrimoniale': _enumToStr(situation),
        'niveau_scolaire_mere': _enumToStr(niveau),
        'autre_niveau_scolaire': autreNiveau,
        'nationalite_mere': nationalite,
        'numero_cni_mere': numeroCni,
        'nombre_enfants_vivants': nombreEnfantsVivants,
        'nombre_deces_foetal': nombreDecesFoetal,
        'date_dernier_deces_enfant':
            dateDernierDecesEnfant?.toIso8601String(),
      };

  factory Mere.fromMap(Map<String, dynamic> m) => Mere(
        nom: _safeStr(m['nom_mere']),
        prenom: _safeStr(m['prenom_mere']),
        nomJeuneFille: m['nom_jeune_fille'],
        dateNaissance: _parseDateTime(m['date_naissance_mere']) ?? DateTime(1970),
        lieuNaissance: _safeStr(m['lieu_naissance_mere']),
        domicile: _safeStr(m['domicile_mere']),
        dureeResidence: _safeStr(m['duree_residence_mere']),
        profession: _safeStr(m['profession_mere']),
        telephone: _safeStr(m['telephone_mere']),
        situation: _enumFromStr(m['situation_matrimoniale'], SituationMatrimoniale.values, SituationMatrimoniale.celibataire),
        niveau: _enumFromStr(m['niveau_scolaire_mere'], NiveauScolaire.values, NiveauScolaire.primaire),
        autreNiveau: m['autre_niveau_scolaire'],
        nationalite: _safeStr(m['nationalite_mere']),
        numeroCni: _safeStr(m['numero_cni_mere']),
        nombreEnfantsVivants: _toInt(m['nombre_enfants_vivants'], 0),
        nombreDecesFoetal: _toInt(m['nombre_deces_foetal'], 0),
        dateDernierDecesEnfant: _parseDateTime(m['date_dernier_deces_enfant']),
      );
}

class Pere {
  final String nom;
  final String prenom;
  final DateTime dateNaissance;
  final String lieuNaissance;
  final String domicile;
  final String profession;
  final String telephone;
  final NiveauScolaire niveau;
  final String nationalite;
  final String numeroCni;

  Pere({
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    required this.lieuNaissance,
    required this.domicile,
    required this.profession,
    required this.telephone,
    required this.niveau,
    required this.nationalite,
    required this.numeroCni,
  });

  Map<String, dynamic> toMap() => {
        'nom_pere': nom,
        'prenom_pere': prenom,
        'date_naissance_pere': dateNaissance.toIso8601String(),
        'lieu_naissance_pere': lieuNaissance,
        'domicile_pere': domicile,
        'profession_pere': profession,
        'telephone_pere': telephone,
        'niveau_scolaire_pere': _enumToStr(niveau),
        'nationalite_pere': nationalite,
        'numero_cni_pere': numeroCni,
      };

  factory Pere.fromMap(Map<String, dynamic> m) => Pere(
        nom: _safeStr(m['nom_pere']),
        prenom: _safeStr(m['prenom_pere']),
        dateNaissance: _parseDateTime(m['date_naissance_pere']) ?? DateTime(1970),
        lieuNaissance: _safeStr(m['lieu_naissance_pere']),
        domicile: _safeStr(m['domicile_pere']),
        profession: _safeStr(m['profession_pere']),
        telephone: _safeStr(m['telephone_pere']),
        niveau: _enumFromStr(m['niveau_scolaire_pere'], NiveauScolaire.values, NiveauScolaire.sans),
        nationalite: _safeStr(m['nationalite_pere']),
        numeroCni: _safeStr(m['numero_cni_pere']),
      );
}

class Declarant {
  final String nom;
  final String prenom;
  final QualiteDeclarant qualite;
  final String telephone;

  Declarant({
    required this.nom,
    required this.prenom,
    required this.qualite,
    required this.telephone,
  });

  Map<String, dynamic> toMap() => {
        'nom_declarant': nom,
        'prenom_declarant': prenom,
        'qualite_declarant': _enumToStr(qualite),
        'telephone_declarant': telephone,
      };

  factory Declarant.fromMap(Map<String, dynamic> m) => Declarant(
        nom: _safeStr(m['nom_declarant']),
        prenom: _safeStr(m['prenom_declarant']),
        qualite: _enumFromStr(m['qualite_declarant'], QualiteDeclarant.values, QualiteDeclarant.pere),
        telephone: _safeStr(m['telephone_declarant']),
      );
}

/// Officier (section réservée, remplie par l'officier)
class OfficierEtatCivil {
  final String nom;
  final String prenom;
  final String qualite;
  final String centreEtatCivil;
  final String signaturePath; // stockage: chemin/ID du fichier signature
  final String? signatureCodeOfficier; // code 6-caractères optionnel
  final DateTime dateReception;

  OfficierEtatCivil({
    required this.nom,
    required this.prenom,
    required this.qualite,
    required this.centreEtatCivil,
    required this.signaturePath,
    this.signatureCodeOfficier,
    required this.dateReception,
  });

  Map<String, dynamic> toMap() => {
        'nom_officier': nom,
        'prenom_officier': prenom,
        'qualite_officier': qualite,
        'centre_etat_civil': centreEtatCivil,
        'signature_officier_path': signaturePath,
        'signature_code_officier': signatureCodeOfficier,
        'date_reception': dateReception.toIso8601String(),
      };

  factory OfficierEtatCivil.fromMap(Map<String, dynamic> m) => OfficierEtatCivil(
        nom: _safeStr(m['nom_officier']),
        prenom: _safeStr(m['prenom_officier']),
        qualite: _safeStr(m['qualite_officier']),
        centreEtatCivil: _safeStr(m['centre_etat_civil']),
        signaturePath: _safeStr(m['signature_officier_path']),
        signatureCodeOfficier: m['signature_code_officier'],
        dateReception: _parseDateTime(m['date_reception']) ?? DateTime.now(),
      );
}

class GeoInfo {
  final String region;
  final String departement;
  final String arrondissement;
  final String aireSante;
  final String formationSanitaire;
  final String localite;

  GeoInfo({
    required this.region,
    required this.departement,
    required this.arrondissement,
    required this.aireSante,
    required this.formationSanitaire,
    required this.localite,
  });

  Map<String, dynamic> toMap() => {
        'region': region,
        'departement': departement,
        'arrondissement': arrondissement,
        'aire_sante': aireSante,
        'formation_sanitaire': formationSanitaire,
        'ville_village_quartier': localite,
      };

  factory GeoInfo.fromMap(Map<String, dynamic> m) => GeoInfo(
        region: _safeStr(m['region']),
        departement: _safeStr(m['departement']),
        arrondissement: _safeStr(m['arrondissement']),
        aireSante: _safeStr(m['aire_sante']),
        formationSanitaire: _safeStr(m['formation_sanitaire']),
        localite: _safeStr(m['ville_village_quartier']),
      );
}

class SignaturesDates {
  final String signatureParentPath; // file path / id
  final String? signatureCodeParent; // 6-char code généré par le système
  final DateTime dateSignatureParent;
  final String signatureDeclarantPath;
  final String? signatureCodeDeclarant; // 6-char code (différente méthode de génération possible)
  final DateTime dateSignatureDeclarant;

  SignaturesDates({
    required this.signatureParentPath,
    this.signatureCodeParent,
    required this.dateSignatureParent,
    required this.signatureDeclarantPath,
    this.signatureCodeDeclarant,
    required this.dateSignatureDeclarant,
  });

  Map<String, dynamic> toMap() => {
        'signature_parent_path': signatureParentPath,
        'signature_code_parent': signatureCodeParent,
        'date_signature_parent': dateSignatureParent.toIso8601String(),
        'signature_declarant_path': signatureDeclarantPath,
        'signature_code_declarant': signatureCodeDeclarant,
        'date_signature_declarant': dateSignatureDeclarant.toIso8601String(),
      };

  factory SignaturesDates.fromMap(Map<String, dynamic> m) => SignaturesDates(
        signatureParentPath: _safeStr(m['signature_parent_path']),
        signatureCodeParent: m['signature_code_parent'],
        dateSignatureParent: _parseDateTime(m['date_signature_parent']) ?? DateTime.now(),
        signatureDeclarantPath: _safeStr(m['signature_declarant_path']),
        signatureCodeDeclarant: m['signature_code_declarant'],
        dateSignatureDeclarant: _parseDateTime(m['date_signature_declarant']) ?? DateTime.now(),
      );
}

/// ===== DRAFT / FINAL SEPARATION =====
class DraftNaissance {
  final String draftId;
  final DateTime createdAt;
  final String createdBy;
  final Enfant enfant;
  final Mere mere;
  final Pere pere;
  final Declarant declarant;
  final GeoInfo geo;
  final SignaturesDates signatures;
  final Map<String, dynamic>? meta;

  DraftNaissance({
    required this.draftId,
    required this.createdAt,
    required this.createdBy,
    required this.enfant,
    required this.mere,
    required this.pere,
    required this.declarant,
    required this.geo,
    required this.signatures,
    this.meta,
  });

  Map<String, dynamic> toMap() => {
        'draft_id': draftId,
        'created_at': createdAt.toIso8601String(),
        'created_by': createdBy,
        ...enfant.toMap(),
        ...mere.toMap(),
        ...pere.toMap(),
        ...declarant.toMap(),
        ...geo.toMap(),
        ...signatures.toMap(),
        'meta': meta,
      };

  factory DraftNaissance.fromMap(Map<String, dynamic> m) => DraftNaissance(
        draftId: _safeStr(m['draft_id']),
        createdAt: _parseDateTime(m['created_at']) ?? DateTime.now(),
        createdBy: _safeStr(m['created_by']),
        enfant: Enfant.fromMap(m),
        mere: Mere.fromMap(m),
        pere: Pere.fromMap(m),
        declarant: Declarant.fromMap(m),
        geo: GeoInfo.fromMap(m),
        signatures: SignaturesDates.fromMap(m),
        meta: m['meta'] as Map<String, dynamic>?,
      );
}

/// Naissance finalisée (après traitement par officier)
class NaissanceFinale {
  final String idActe;
  final String idNaissance;
  final String referenceActe;
  final DateTime dateFinalisation;
  final Enfant enfant;
  final Mere mere;
  final Pere pere;
  final Declarant declarant;
  final GeoInfo geo;
  final SignaturesDates signatures;
  final OfficierEtatCivil? officier;
  final String statutValidation; // en_cours | signe | archive | rejete
  final String? hashBlockchain;
  final DateTime? horodatageBlockchain;
  final String createdBy;
  final DateTime createdAt;
  final String updatedBy;
  final DateTime updatedAt;

  NaissanceFinale({
    required this.idActe,
    required this.idNaissance,
    required this.referenceActe,
    required this.dateFinalisation,
    required this.enfant,
    required this.mere,
    required this.pere,
    required this.declarant,
    required this.geo,
    required this.signatures,
    this.officier,
    this.statutValidation = 'en_cours',
    this.hashBlockchain,
    this.horodatageBlockchain,
    required this.createdBy,
    required this.createdAt,
    required this.updatedBy,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    final m = <String, dynamic>{
      'id_acte': idActe,
      'id_naissance': idNaissance,
      'reference_acte': referenceActe,
      'date_finalisation': dateFinalisation.toIso8601String(),
      ...enfant.toMap(),
      ...mere.toMap(),
      ...pere.toMap(),
      ...declarant.toMap(),
      ...geo.toMap(),
      ...signatures.toMap(),
      'statut_validation': statutValidation,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_by': updatedBy,
      'updated_at': updatedAt.toIso8601String(),
    };
    if (officier != null) {
      m['officier'] = officier!.toMap();
    }
    if (hashBlockchain != null) {
      m['hash_blockchain'] = hashBlockchain;
    }
    if (horodatageBlockchain != null) {
      m['horodatage_blockchain'] = horodatageBlockchain!.toIso8601String();
    }
    return m;
  }

  factory NaissanceFinale.fromMap(Map<String, dynamic> m) => NaissanceFinale(
        idActe: _safeStr(m['id_acte']),
        idNaissance: _safeStr(m['id_naissance']),
        referenceActe: _safeStr(m['reference_acte']),
        dateFinalisation: _parseDateTime(m['date_finalisation']) ?? DateTime.now(),
        enfant: Enfant.fromMap(m),
        mere: Mere.fromMap(m),
        pere: Pere.fromMap(m),
        declarant: Declarant.fromMap(m),
        geo: GeoInfo.fromMap(m),
        signatures: SignaturesDates.fromMap(m),
        officier: m['officier'] != null
            ? OfficierEtatCivil.fromMap(Map<String, dynamic>.from(m['officier']))
            : null,
        statutValidation: _safeStr(m['statut_validation'], 'en_cours'),
        hashBlockchain: m['hash_blockchain'],
        horodatageBlockchain: _parseDateTime(m['horodatage_blockchain']),
        createdBy: _safeStr(m['created_by']),
        createdAt: _parseDateTime(m['created_at']) ?? DateTime.now(),
        updatedBy: _safeStr(m['updated_by']),
        updatedAt: _parseDateTime(m['updated_at']) ?? DateTime.now(),
      );

  String toJson() => json.encode(toMap());
  factory NaissanceFinale.fromJson(String src) =>
      NaissanceFinale.fromMap(json.decode(src) as Map<String, dynamic>);

  NaissanceFinale copyWith({
    String? statutValidation,
    String? hashBlockchain,
    DateTime? horodatageBlockchain,
    OfficierEtatCivil? officier,
    String? updatedBy,
    DateTime? updatedAt,
  }) {
    return NaissanceFinale(
      idActe: idActe,
      idNaissance: idNaissance,
      referenceActe: referenceActe,
      dateFinalisation: dateFinalisation,
      enfant: enfant,
      mere: mere,
      pere: pere,
      declarant: declarant,
      geo: geo,
      signatures: signatures,
      officier: officier ?? this.officier,
      statutValidation: statutValidation ?? this.statutValidation,
      hashBlockchain: hashBlockchain ?? this.hashBlockchain,
      horodatageBlockchain: horodatageBlockchain ?? this.horodatageBlockchain,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedBy: updatedBy ?? this.updatedBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  List<String> validateBusinessRules() {
    final errors = <String>[];

    // Enfant
    if (enfant.nom.trim().isEmpty) {
      errors.add('nom_enfant requis');
    }
    if (enfant.prenom.trim().isEmpty) {
      errors.add('prenom_enfant requis');
    }
    if (enfant.poidsKg <= 0 || enfant.poidsKg > 10) {
      errors.add('poids_enfant hors plage (kg)');
    }
    if (enfant.tailleCm <= 0 || enfant.tailleCm > 120) {
      errors.add('taille_enfant hors plage (cm)');
    }
    if (enfant.assistant == AssistantNaissance.autre) {
      if (enfant.autreAssistant == null || enfant.autreAssistant!.trim().isEmpty) {
        errors.add('autre_assistant requis si assistant=autre');
      }
    }

    // Parents
    if (mere.numeroCni.trim().isEmpty) {
      errors.add('numero_cni_mere requis');
    }
    if (pere.numeroCni.trim().isEmpty) {
      errors.add('numero_cni_pere requis');
    }

    // Signatures (parent/declarant)
    if (signatures.signatureParentPath.trim().isEmpty) {
      errors.add('signature_parent_path requise');
    }
    if (signatures.signatureDeclarantPath.trim().isEmpty) {
      errors.add('signature_declarant_path requise');
    }

    // Signature codes (if present, must be 6-char)
    if (signatures.signatureCodeParent != null) {
      if (!_isValidSignatureCode(signatures.signatureCodeParent)) {
        errors.add('signature_code_parent invalide (doit être 6 caractères alphanumériques)');
      }
    }
    if (signatures.signatureCodeDeclarant != null) {
      if (!_isValidSignatureCode(signatures.signatureCodeDeclarant)) {
        errors.add('signature_code_declarant invalide (doit être 6 caractères alphanumériques)');
      }
    }

    // Officier (si présent)
    if (officier != null) {
      if (officier!.signaturePath.trim().isEmpty) {
        errors.add('signature_officier_path requise');
      }
      if (officier!.signatureCodeOfficier != null) {
        if (!_isValidSignatureCode(officier!.signatureCodeOfficier)) {
          errors.add('signature_code_officier invalide');
        }
      }
    }

    return errors;
  }
}