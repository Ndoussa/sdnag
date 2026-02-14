// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../widgets/form_widgets.dart';
import '../database/local_db_helper_web.dart';
import 'page_impression.dart';

class PageDeclaration extends StatefulWidget {
  const PageDeclaration({super.key});
  @override
  State<PageDeclaration> createState() => _PageDeclarationState();
}

class _PageDeclarationState extends State<PageDeclaration>
    with SingleTickerProviderStateMixin {
  // Global form key
  final _formKey = GlobalKey<FormState>();

  // SECTION ENFANT
  final nomEnfantCtrl = TextEditingController();
  final prenomEnfantCtrl = TextEditingController();
  final lieuNaissanceCtrl = TextEditingController();
  DateTime? dateNaissance;
  TimeOfDay? heureNaissance;
  String sexe = 'masculin';
  String typeNaissance = 'simple';
  final rangNaissanceCtrl = TextEditingController();
  final poidsCtrl = TextEditingController();
  final tailleCtrl = TextEditingController();
  String assistantNaissance = 'aucune';
  final autreAssistantCtrl = TextEditingController();

  // SECTION MERE
  final nomMereCtrl = TextEditingController();
  final prenomMereCtrl = TextEditingController();
  final nomJeuneFilleCtrl = TextEditingController();
  DateTime? dateNaissanceMere;
  final lieuNaissanceMereCtrl = TextEditingController();
  final domicileMereCtrl = TextEditingController();
  final dureeResidenceMereCtrl = TextEditingController();
  final professionMereCtrl = TextEditingController();
  final telephoneMereCtrl = TextEditingController();
  String situationMatrimoniale = 'celibataire';
  String niveauScolaireMere = 'primaire';
  final autreNiveauScolaireCtrl = TextEditingController();
  final nationaliteMereCtrl = TextEditingController();
  final numeroCniMereCtrl = TextEditingController();
  final nombreEnfantsVivantsCtrl = TextEditingController();
  final nombreDecesFoetalCtrl = TextEditingController();
  DateTime? dateDernierDecesEnfant;

  // SECTION PERE
  final nomPereCtrl = TextEditingController();
  final prenomPereCtrl = TextEditingController();
  DateTime? dateNaissancePere;
  final lieuNaissancePereCtrl = TextEditingController();
  final domicilePereCtrl = TextEditingController();
  final professionPereCtrl = TextEditingController();
  final telephonePereCtrl = TextEditingController();
  String niveauScolairePere = 'sans';
  final nationalitePereCtrl = TextEditingController();
  final numeroCniPereCtrl = TextEditingController();

  // SECTION DECLARANT
  final nomDeclarantCtrl = TextEditingController();
  final prenomDeclarantCtrl = TextEditingController();
  String qualiteDeclarant = 'pere';
  final telephoneDeclarantCtrl = TextEditingController();

  // SECTION GEO
  final regionCtrl = TextEditingController();
  final departementCtrl = TextEditingController();
  final arrondissementCtrl = TextEditingController();
  final aireSanteCtrl = TextEditingController();
  final formationSanitaireCtrl = TextEditingController();
  final localiteCtrl = TextEditingController();

  // SIGNATURES ÉLECTRONIQUES
  final signatureParentCtrl = TextEditingController();
  final signatureDeclarantCtrl = TextEditingController();
  DateTime? dateSignatureParent;
  DateTime? dateSignatureDeclarant;

  // Etat UI
  bool afficherFormulaire = false;
  String filtreSexe = 'tous';
  String filtreStatut = 'tous';

  // Liste et décès
  List<Map<String, dynamic>> naissances = [];
  Map<String, bool> decesDeclares = {};

  // Anim
  late AnimationController animController;
  late Animation<Offset> animOffset;

  @override
  void initState() {
    super.initState();
    _initialiserAnimation();
    _chargerDonnees();
  }

  void _initialiserAnimation() {
    animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    animOffset = Tween<Offset>(
      begin: const Offset(1.0, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animController, curve: Curves.easeOut));
  }

  Future<void> _chargerDonnees() async {
    await _chargerNaissances();
    await _chargerDeces();
  }

  Future<void> _chargerNaissances() async {
    final result = await LocalDBHelperWeb.getNaissances();
    setState(() {
      naissances = result.map((e) {
        final map = Map<String, dynamic>.from(e.value);
        map['id'] = e.key;
        return map;
      }).toList();
    });
  }

  Future<void> _chargerDeces() async {
    final result = await LocalDBHelperWeb.getDeces();
    setState(() {
      decesDeclares = {
        for (var d in result) d['id_naissance'].toString(): true
      };
    });
  }

  void toggleFormulaire() {
    setState(() {
      afficherFormulaire = !afficherFormulaire;
      if (afficherFormulaire) {
        animController.forward();
      } else {
        animController.reverse();
      }
    });
  }

  String _formatTimeOfDay(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // Génération de signatures électroniques
  String _genererSignatureElectronique(String nom, String prenom, String? cni, String? telephone) {
    final random = Random();
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    
    String initiales = '';
    if (nom.isNotEmpty) initiales += nom.substring(0, 1).toUpperCase();
    if (prenom.isNotEmpty) initiales += prenom.substring(0, 1).toUpperCase();
    
    String suffixe = '';
    if (telephone != null && telephone.isNotEmpty && telephone.length >= 2) {
      suffixe = telephone.substring(telephone.length - 2);
    } else {
      suffixe = (random.nextInt(90) + 10).toString();
    }
    
    String caractereAleatoire = chars[random.nextInt(chars.length)];
    
    return '$initiales$suffixe$caractereAleatoire';
  }

  String _genererSignatureDeclarant(String nom, String prenom, String qualite) {
    final random = Random();
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    
    String initiales = '';
    if (nom.isNotEmpty) initiales += nom.substring(0, 1).toUpperCase();
    if (prenom.isNotEmpty) initiales += prenom.substring(0, 1).toUpperCase();
    
    String codeQualite = 'P';
    switch (qualite) {
      case 'mere': 
        codeQualite = 'M'; 
        break;
      case 'personneEnCharge': 
        codeQualite = 'C'; 
        break;
      default: 
        codeQualite = 'P';
    }
    
    String aleatoire = '';
    for (int i = 0; i < 3; i++) {
      aleatoire += chars[random.nextInt(chars.length)];
    }
    
    return '$initiales$codeQualite$aleatoire';
  }

  void _genererSignatureParent() {
    if (nomMereCtrl.text.isEmpty || prenomMereCtrl.text.isEmpty || 
        nomPereCtrl.text.isEmpty || prenomPereCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez d'abord renseigner les noms des parents")),
      );
      return;
    }

    final signatureMere = _genererSignatureElectronique(
      nomMereCtrl.text, 
      prenomMereCtrl.text, 
      numeroCniMereCtrl.text,
      telephoneMereCtrl.text
    );

    final signaturePere = _genererSignatureElectronique(
      nomPereCtrl.text, 
      prenomPereCtrl.text, 
      numeroCniPereCtrl.text,
      telephonePereCtrl.text
    );

    final signatureParent = '$signatureMere-$signaturePere';
    
    setState(() {
      signatureParentCtrl.text = signatureParent;
      dateSignatureParent = DateTime.now();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Signature parent générée: $signatureParent")),
    );
  }

  void _genererSignatureDeclarantAutomatique() {
    if (nomDeclarantCtrl.text.isEmpty || prenomDeclarantCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez d'abord renseigner le nom du déclarant")),
      );
      return;
    }

    final signature = _genererSignatureDeclarant(
      nomDeclarantCtrl.text,
      prenomDeclarantCtrl.text,
      qualiteDeclarant
    );

    setState(() {
      signatureDeclarantCtrl.text = signature;
      dateSignatureDeclarant = DateTime.now();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Signature déclarant générée: $signature")),
    );
  }

  Future<void> enregistrerNaissance() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez corriger les erreurs du formulaire."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (dateNaissance == null || heureNaissance == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Date et heure de naissance sont requises."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (assistantNaissance == 'autre' && autreAssistantCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez préciser l'assistant ('Autre')."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (signatureParentCtrl.text.isEmpty || signatureDeclarantCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Les signatures électroniques sont requises."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final data = <String, dynamic>{
      'reference_acte': 'NAI-${DateTime.now().millisecondsSinceEpoch}',
      'nom_enfant': nomEnfantCtrl.text.trim(),
      'prenom_enfant': prenomEnfantCtrl.text.trim(),
      'date_naissance': dateNaissance!.toIso8601String(),
      'heure_naissance': _formatTimeOfDay(heureNaissance!),
      'lieu_naissance': lieuNaissanceCtrl.text.trim(),
      'sexe': sexe,
      'type_naissance': typeNaissance,
      'rang_naissance': int.tryParse(rangNaissanceCtrl.text.trim()) ?? 1,
      'poids_kg': double.tryParse(poidsCtrl.text.trim()) ?? 0.0,
      'taille_cm': double.tryParse(tailleCtrl.text.trim()) ?? 0.0,
      'assistant_naissance': assistantNaissance,
      'autre_assistant': assistantNaissance == 'autre'
          ? autreAssistantCtrl.text.trim()
          : null,
      'nom_mere': nomMereCtrl.text.trim(),
      'prenom_mere': prenomMereCtrl.text.trim(),
      'nom_jeune_fille': nomJeuneFilleCtrl.text.trim().isEmpty
          ? null
          : nomJeuneFilleCtrl.text.trim(),
      'date_naissance_mere':
          dateNaissanceMere?.toIso8601String() ?? DateTime(1970).toIso8601String(),
      'lieu_naissance_mere': lieuNaissanceMereCtrl.text.trim(),
      'domicile_mere': domicileMereCtrl.text.trim(),
      'duree_residence_mere': dureeResidenceMereCtrl.text.trim(),
      'profession_mere': professionMereCtrl.text.trim(),
      'telephone_mere': telephoneMereCtrl.text.trim(),
      'situation_matrimoniale': situationMatrimoniale,
      'niveau_scolaire_mere': niveauScolaireMere,
      'autre_niveau_scolaire': niveauScolaireMere == 'autre'
          ? autreNiveauScolaireCtrl.text.trim()
          : null,
      'nationalite_mere': nationaliteMereCtrl.text.trim(),
      'numero_cni_mere': numeroCniMereCtrl.text.trim(),
      'nombre_enfants_vivants':
          int.tryParse(nombreEnfantsVivantsCtrl.text.trim()) ?? 0,
      'nombre_deces_foetal':
          int.tryParse(nombreDecesFoetalCtrl.text.trim()) ?? 0,
      'date_dernier_deces_enfant':
          dateDernierDecesEnfant?.toIso8601String(),
      'nom_pere': nomPereCtrl.text.trim(),
      'prenom_pere': prenomPereCtrl.text.trim(),
      'date_naissance_pere':
          dateNaissancePere?.toIso8601String() ?? DateTime(1970).toIso8601String(),
      'lieu_naissance_pere': lieuNaissancePereCtrl.text.trim(),
      'domicile_pere': domicilePereCtrl.text.trim(),
      'profession_pere': professionPereCtrl.text.trim(),
      'telephone_pere': telephonePereCtrl.text.trim(),
      'niveau_scolaire_pere': niveauScolairePere,
      'nationalite_pere': nationalitePereCtrl.text.trim(),
      'numero_cni_pere': numeroCniPereCtrl.text.trim(),
      'nom_declarant': nomDeclarantCtrl.text.trim(),
      'prenom_declarant': prenomDeclarantCtrl.text.trim(),
      'qualite_declarant': qualiteDeclarant,
      'telephone_declarant': telephoneDeclarantCtrl.text.trim(),
      'region': regionCtrl.text.trim(),
      'departement': departementCtrl.text.trim(),
      'arrondissement': arrondissementCtrl.text.trim(),
      'aire_sante': aireSanteCtrl.text.trim(),
      'formation_sanitaire': formationSanitaireCtrl.text.trim(),
      'ville_village_quartier': localiteCtrl.text.trim(),
      'signature_parent': signatureParentCtrl.text.trim(),
      'date_signature_parent': dateSignatureParent?.toIso8601String(),
      'signature_declarant': signatureDeclarantCtrl.text.trim(),
      'date_signature_declarant': dateSignatureDeclarant?.toIso8601String(),
      'statut_validation': 'en_cours',
      'date_creation': DateTime.now().toIso8601String(),
    };

    await LocalDBHelperWeb.ajouterNaissance(data);
    await _chargerDonnees();
    _resetForm();
    toggleFormulaire();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Déclaration enregistrée avec succès"),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _resetForm() {
    for (final c in [
      nomEnfantCtrl,
      prenomEnfantCtrl,
      lieuNaissanceCtrl,
      rangNaissanceCtrl,
      poidsCtrl,
      tailleCtrl,
      autreAssistantCtrl,
      nomMereCtrl,
      prenomMereCtrl,
      nomJeuneFilleCtrl,
      lieuNaissanceMereCtrl,
      domicileMereCtrl,
      dureeResidenceMereCtrl,
      professionMereCtrl,
      telephoneMereCtrl,
      autreNiveauScolaireCtrl,
      nationaliteMereCtrl,
      numeroCniMereCtrl,
      nombreEnfantsVivantsCtrl,
      nombreDecesFoetalCtrl,
      nomPereCtrl,
      prenomPereCtrl,
      lieuNaissancePereCtrl,
      domicilePereCtrl,
      professionPereCtrl,
      telephonePereCtrl,
      nationalitePereCtrl,
      numeroCniPereCtrl,
      nomDeclarantCtrl,
      prenomDeclarantCtrl,
      telephoneDeclarantCtrl,
      regionCtrl,
      departementCtrl,
      arrondissementCtrl,
      aireSanteCtrl,
      formationSanitaireCtrl,
      localiteCtrl,
      signatureParentCtrl,
      signatureDeclarantCtrl,
    ]) {
      c.clear();
    }
    setState(() {
      dateNaissance = null;
      heureNaissance = null;
      sexe = 'masculin';
      typeNaissance = 'simple';
      assistantNaissance = 'aucune';
      dateNaissanceMere = null;
      dateDernierDecesEnfant = null;
      dateNaissancePere = null;
      niveauScolairePere = 'sans';
      situationMatrimoniale = 'celibataire';
      niveauScolaireMere = 'primaire';
      dateSignatureParent = null;
      dateSignatureDeclarant = null;
      qualiteDeclarant = 'pere';
    });
  }

  // Fonctions d'exportation
  Future<void> _exporterListePDF() async {
    final pdf = pw.Document();
    final filteredNaissances = _getFilteredNaissances();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('Liste des Naissances - ${DateFormat('dd/MM/yyyy').format(DateTime.now())}'),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                context: context,
                data: [
                  ['Nom', 'Prénom', 'Sexe', 'Date Naiss.', 'Lieu', 'Mère', 'Père', 'Statut'],
                  ...filteredNaissances.map((naissance) => [
                    naissance['nom_enfant'] ?? '',
                    naissance['prenom_enfant'] ?? '',
                    _labelSexe(naissance['sexe']?.toString()),
                    naissance['date_naissance'] != null 
                      ? DateFormat('dd/MM/yyyy').format(DateTime.parse(naissance['date_naissance']))
                      : '',
                    naissance['lieu_naissance'] ?? '',
                    '${naissance['prenom_mere']} ${naissance['nom_mere']}',
                    '${naissance['prenom_pere']} ${naissance['nom_pere']}',
                    decesDeclares.containsKey(naissance['id']?.toString()) ? 'Décédé' : 'Vivant',
                  ]).toList(),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> _exporterDeclarationPDF(Map<String, dynamic> naissance) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('Déclaration de Naissance - ${naissance['reference_acte']}'),
              ),
              pw.SizedBox(height: 20),
              _buildPDFSection('Enfant', [
                'Nom: ${naissance['nom_enfant']}',
                'Prénom: ${naissance['prenom_enfant']}',
                'Sexe: ${_labelSexe(naissance['sexe']?.toString())}',
                'Date de naissance: ${naissance['date_naissance'] != null ? DateFormat('dd/MM/yyyy').format(DateTime.parse(naissance['date_naissance'])) : ''}',
                'Lieu: ${naissance['lieu_naissance']}',
                'Type: ${_labelType(naissance['type_naissance']?.toString())}',
                'Poids: ${naissance['poids_kg']} kg',
                'Taille: ${naissance['taille_cm']} cm',
              ]),
              _buildPDFSection('Mère', [
                'Nom: ${naissance['nom_mere']}',
                'Prénom: ${naissance['prenom_mere']}',
                'CNI: ${naissance['numero_cni_mere']}',
                'Téléphone: ${naissance['telephone_mere']}',
              ]),
              _buildPDFSection('Père', [
                'Nom: ${naissance['nom_pere']}',
                'Prénom: ${naissance['prenom_pere']}',
                'CNI: ${naissance['numero_cni_pere']}',
                'Téléphone: ${naissance['telephone_pere']}',
              ]),
              _buildPDFSection('Signatures', [
                'Signature parent: ${naissance['signature_parent']}',
                'Signature déclarant: ${naissance['signature_declarant']}',
              ]),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  pw.Widget _buildPDFSection(String title, List<String> items) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          ...items.map((item) => pw.Text(item)).toList(),
        ],
      ),
    );
  }

  // Filtrage des données
  List<Map<String, dynamic>> _getFilteredNaissances() {
    var filtered = naissances;

    if (filtreSexe != 'tous') {
      filtered = filtered.where((n) => n['sexe'] == filtreSexe).toList();
    }

    if (filtreStatut != 'tous') {
      filtered = filtered.where((n) {
        final id = n['id']?.toString() ?? '';
        final decede = decesDeclares.containsKey(id);
        return filtreStatut == 'decedes' ? decede : !decede;
      }).toList();
    }

    return filtered;
  }

  // Archivage - Version corrigée
  Future<void> _archiverNaissance(String id) async {
    // Implémentation basique d'archivage
    final naissance = naissances.firstWhere((n) => n['id']?.toString() == id);
    final dataArchive = Map<String, dynamic>.from(naissance);
    dataArchive['archive'] = true;
    dataArchive['date_archivage'] = DateTime.now().toIso8601String();
    
    await LocalDBHelperWeb.ajouterNaissance(dataArchive);
    await _chargerDonnees();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Naissance archivée avec succès")),
    );
  }

  // Boîte de dialogue pour déclarer un décès
  void _ouvrirDialogDeces(String idNaissance) {
    final lieuDeces = TextEditingController();
    final causeDeces = TextEditingController();
    DateTime? dateDeces;
    TimeOfDay? heureDeces;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Déclarer un décès",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
          ),
          content: SingleChildScrollView(
            child: StatefulBuilder(builder: (context, setStateDialog) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Veuillez fournir les détails du décès",
                      style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 12),
                  ListTile(
                    title: const Text("Date du décès *"),
                    subtitle: Text(dateDeces != null
                        ? DateFormat('dd/MM/yyyy').format(dateDeces!)
                        : "Non sélectionnée"),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setStateDialog(() => dateDeces = picked);
                      }
                    },
                  ),
                  ListTile(
                    title: const Text("Heure du décès"),
                    subtitle: Text(heureDeces != null
                        ? heureDeces!.format(context)
                        : "Non sélectionnée"),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (picked != null) {
                        setStateDialog(() => heureDeces = picked);
                      }
                    },
                  ),
                  TextFormField(
                    controller: lieuDeces,
                    decoration: const InputDecoration(
                      labelText: "Lieu du décès *",
                      icon: Icon(Icons.location_on),
                    ),
                  ),
                  TextFormField(
                    controller: causeDeces,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: "Cause du décès",
                      icon: Icon(Icons.medical_services),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text("* Champs obligatoires",
                      style: TextStyle(
                          fontStyle: FontStyle.italic, color: Colors.red)),
                ],
              );
            }),
          ),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text("Enregistrer le décès"),
              onPressed: () async {
                if (dateDeces == null || lieuDeces.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Date et lieu sont requis")),
                  );
                  return;
                }
                await LocalDBHelperWeb.enregistrerDeces({
                  'id_naissance': idNaissance,
                  'date_deces': dateDeces!.toIso8601String(),
                  'heure_deces': heureDeces != null
                      ? _formatTimeOfDay(heureDeces!)
                      : "",
                  'lieu_deces': lieuDeces.text.trim(),
                  'cause': causeDeces.text.trim(),
                });
                await _chargerDeces();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Décès déclaré avec succès")),
                );
              },
            )
          ],
        );
      },
    );
  }

  // Détails d'une naissance
  void _ouvrirDetailsNaissance(Map<String, dynamic> naissance) {
    final id = naissance['id']?.toString() ?? '';
    final decede = id.isNotEmpty && decesDeclares.containsKey(id);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Détails de naissance",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detail("Nom", naissance['nom_enfant']?.toString()),
                _detail("Prénom", naissance['prenom_enfant']?.toString()),
                _detail("Sexe", _labelSexe(naissance['sexe']?.toString())),
                _detail(
                    "Date de naissance",
                    naissance['date_naissance'] != null
                        ? DateFormat('dd/MM/yyyy').format(
                            DateTime.parse(naissance['date_naissance']))
                        : null),
                _detail("Heure de naissance",
                    naissance['heure_naissance']?.toString()),
                _detail(
                    "Type de naissance",
                    _labelType(naissance['type_naissance']?.toString())),
                _detail("Rang",
                    naissance['rang_naissance']?.toString() ?? "—"),
                _detail("Poids (kg)",
                    naissance['poids_kg']?.toString() ?? "—"),
                _detail("Taille (cm)",
                    naissance['taille_cm']?.toString() ?? "—"),
                _detail(
                    "Assistant",
                    _labelAssistant(
                        naissance['assistant_naissance']?.toString())),
                _detail("Lieu", naissance['lieu_naissance']?.toString()),
                const Divider(),
                _detail("Mère", "${naissance['prenom_mere']} ${naissance['nom_mere']}"),
                _detail("CNI mère", naissance['numero_cni_mere']?.toString()),
                _detail("Téléphone mère", naissance['telephone_mere']?.toString()),
                const Divider(),
                _detail("Père", "${naissance['prenom_pere']} ${naissance['nom_pere']}"),
                _detail("CNI père", naissance['numero_cni_pere']?.toString()),
                _detail("Téléphone père", naissance['telephone_pere']?.toString()),
                const Divider(),
                _detail("Déclarant", "${naissance['prenom_declarant']} ${naissance['nom_declarant']}"),
                _detail("Qualité", _labelQualite(naissance['qualite_declarant']?.toString())),
                _detail("Téléphone déclarant", naissance['telephone_declarant']?.toString()),
                const Divider(),
                _detail("Région", naissance['region']?.toString()),
                _detail("Département", naissance['departement']?.toString()),
                _detail("Arrondissement", naissance['arrondissement']?.toString()),
                _detail("Aire de santé", naissance['aire_sante']?.toString()),
                _detail("Formation sanitaire", naissance['formation_sanitaire']?.toString()),
                _detail("Localité", naissance['ville_village_quartier']?.toString()),
                const Divider(),
                const Text("Signatures", style: TextStyle(fontWeight: FontWeight.bold)),
                _detail("Signature parent", naissance['signature_parent']?.toString()),
                _detail(
                    "Date signature parent",
                    naissance['date_signature_parent'] != null
                        ? DateFormat('dd/MM/yyyy').format(
                            DateTime.parse(naissance['date_signature_parent']))
                        : null),
                _detail("Signature déclarant", naissance['signature_declarant']?.toString()),
                _detail(
                    "Date signature déclarant",
                    naissance['date_signature_declarant'] != null
                        ? DateFormat('dd/MM/yyyy').format(
                            DateTime.parse(naissance['date_signature_declarant']))
                        : null),
                const SizedBox(height: 16),
                if (decede) ...[
                  const Divider(),
                  const Text("Décès déclaré",
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                  _detail(
                      "Date du décès",
                      naissance['date_deces'] != null
                          ? DateFormat('dd/MM/yyyy').format(
                              DateTime.parse(naissance['date_deces']))
                          : null),
                  _detail("Heure du décès", naissance['heure_deces']?.toString()),
                  _detail("Lieu du décès", naissance['lieu_deces']?.toString()),
                  _detail("Cause", naissance['cause']?.toString() ?? "Non spécifiée"),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Fermer"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.print),
              label: const Text("Imprimer"),
              onPressed: () => _imprimerDeclaration(naissance, decede),
            ),
          ],
        );
      },
    );
  }

  void _imprimerDeclaration(Map<String, dynamic> naissance, bool decede) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PageImpressionDeclaration(
          naissance: naissance,
          decede: decede,
        ),
      ),
    );
  }

  // Fonctions utilitaires pour les labels
  String _labelSexe(String? v) => v == 'feminin' ? 'Féminin' : 'Masculin';
  
  String _labelType(String? v) {
    switch (v) {
      case 'gemellaire': return 'Gémellaire';
      case 'triple': return 'Triplé';
      case 'multiple': return 'Multiple';
      default: return 'Simple';
    }
  }

  String _labelAssistant(String? v) {
    switch (v) {
      case 'medecin': return 'Médecin';
      case 'sageFemme': return 'Sage-femme';
      case 'infirmiere': return 'Infirmière';
      case 'accoucheuseTraditionnelle': return 'Accoucheuse traditionnelle';
      case 'autre': return 'Autre (précisé)';
      default: return 'Aucune';
    }
  }

  String _labelQualite(String? v) {
    switch (v) {
      case 'mere': return 'Mère';
      case 'personneEnCharge': return "Personne en charge";
      default: return 'Père';
    }
  }

  Widget _detail(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 180,
            child: Text("$label :", style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value ?? "Non renseigné")),
        ],
      ),
    );
  }

  // Fonction utilitaire pour créer un TextFormField avec validation
  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredNaissances = _getFilteredNaissances();
    final stats = _calculerStatistiques();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Déclaration de Naissance"),
        actions: [
          if (!afficherFormulaire) ...[
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              tooltip: "Exporter en PDF",
              onPressed: _exporterListePDF,
            ),
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: "Nouvelle déclaration",
              onPressed: toggleFormulaire,
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: "Fermer le formulaire",
              onPressed: toggleFormulaire,
            ),
          ],
        ],
      ),
      body: Stack(
        children: [
          // Liste principale
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Filtres et statistiques
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: filtreSexe,
                                decoration: const InputDecoration(
                                  labelText: "Filtrer par sexe",
                                  contentPadding: EdgeInsets.symmetric(horizontal: 8),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'tous', child: Text('Tous')),
                                  DropdownMenuItem(value: 'masculin', child: Text('Masculin')),
                                  DropdownMenuItem(value: 'feminin', child: Text('Féminin')),
                                ],
                                onChanged: (v) => setState(() => filtreSexe = v ?? 'tous'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: filtreStatut,
                                decoration: const InputDecoration(
                                  labelText: "Filtrer par statut",
                                  contentPadding: EdgeInsets.symmetric(horizontal: 8),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'tous', child: Text('Tous')),
                                  DropdownMenuItem(value: 'vivants', child: Text('Enfants vivants')),
                                  DropdownMenuItem(value: 'decedes', child: Text('Enfants décédés')),
                                ],
                                onChanged: (v) => setState(() => filtreStatut = v ?? 'tous'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatCard("Total", stats['total'].toString(), Icons.people),
                            _buildStatCard("Garçons", stats['garcons'].toString(), Icons.boy),
                            _buildStatCard("Filles", stats['filles'].toString(), Icons.girl),
                            _buildStatCard("Décédés", stats['decedes'].toString(), Icons.heart_broken),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Liste des naissances
                Expanded(
                  child: filteredNaissances.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.child_care, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text("Aucune naissance enregistrée", style: TextStyle(fontSize: 16, color: Colors.grey)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredNaissances.length,
                          itemBuilder: (context, index) {
                            final naissance = filteredNaissances[index];
                            final id = naissance['id']?.toString() ?? '';
                            final decede = decesDeclares.containsKey(id);
                            
                            return _buildNaissanceCard(naissance, decede, id);
                          },
                        ),
                ),
              ],
            ),
          ),

          // Formulaire overlay
          if (afficherFormulaire)
            SlideTransition(
              position: animOffset,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      const Text(
                        "Nouvelle Déclaration de Naissance",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),

                      // SECTION ENFANT
                      _sectionTitle(context, "Section 1 — Renseignements sur l'enfant"),
                      _rowTwo(
                        _buildTextFormField(
                          controller: nomEnfantCtrl,
                          label: "Nom de l'enfant *",
                          validator: _required,
                        ),
                        _buildTextFormField(
                          controller: prenomEnfantCtrl,
                          label: "Prénom(s) de l'enfant *",
                          validator: _required,
                        ),
                      ),
                      _rowTwo(
                        DropdownButtonFormField<String>(
                          value: sexe,
                          decoration: const InputDecoration(labelText: "Sexe *"),
                          items: const [
                            DropdownMenuItem(value: 'masculin', child: Text('Masculin')),
                            DropdownMenuItem(value: 'feminin', child: Text('Féminin')),
                          ],
                          onChanged: (v) => setState(() => sexe = v ?? 'masculin'),
                          validator: _required,
                        ),
                        DropdownButtonFormField<String>(
                          value: typeNaissance,
                          decoration: const InputDecoration(labelText: "Type de naissance *"),
                          items: const [
                            DropdownMenuItem(value: 'simple', child: Text('Simple')),
                            DropdownMenuItem(value: 'gemellaire', child: Text('Gémellaire')),
                            DropdownMenuItem(value: 'triple', child: Text('Triplé')),
                            DropdownMenuItem(value: 'multiple', child: Text('Multiple')),
                          ],
                          onChanged: (v) => setState(() => typeNaissance = v ?? 'simple'),
                          validator: _required,
                        ),
                      ),
                      _rowTwo(
                        BoutonDate(
                          key: const ValueKey("dateNaissance"),
                          label: "Date de naissance *",
                          selectedDate: dateNaissance,
                          onSelect: (d) => setState(() => dateNaissance = d),
                        ),
                        BoutonHeure(
                          key: const ValueKey("heureNaissance"),
                          label: "Heure de naissance *",
                          selectedTime: heureNaissance,
                          onSelect: (t) => setState(() => heureNaissance = t),
                        ),
                      ),
                      _buildTextFormField(
                        controller: lieuNaissanceCtrl,
                        label: "Lieu de naissance *",
                        validator: _required,
                      ),
                      _rowTwo(
                        _buildTextFormField(
                          controller: rangNaissanceCtrl,
                          label: "Rang de naissance *",
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return "Champ requis";
                            final n = int.tryParse(v.trim());
                            if (n == null || n < 1) return "Rang invalide (>=1)";
                            return null;
                          },
                        ),
                        DropdownButtonFormField<String>(
                          value: assistantNaissance,
                          decoration: const InputDecoration(labelText: "Assistant à la naissance *"),
                          items: const [
                            DropdownMenuItem(value: 'medecin', child: Text('Médecin')),
                            DropdownMenuItem(value: 'sageFemme', child: Text('Sage-femme')),
                            DropdownMenuItem(value: 'infirmiere', child: Text('Infirmière')),
                            DropdownMenuItem(value: 'accoucheuseTraditionnelle', child: Text('Accoucheuse traditionnelle')),
                            DropdownMenuItem(value: 'aucune', child: Text('Aucune')),
                            DropdownMenuItem(value: 'autre', child: Text('Autre')),
                          ],
                          onChanged: (v) => setState(() => assistantNaissance = v ?? 'aucune'),
                          validator: _required,
                        ),
                      ),
                      if (assistantNaissance == 'autre')
                        _buildTextFormField(
                          controller: autreAssistantCtrl,
                          label: "Précisez l'assistant *",
                          validator: _required,
                        ),
                      _rowTwo(
                        _buildTextFormField(
                          controller: poidsCtrl,
                          label: "Poids (kg) *",
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return "Champ requis";
                            final d = double.tryParse(v.trim());
                            if (d == null || d < 0.3 || d > 10) return "Poids invalide (0.3–10)";
                            return null;
                          },
                        ),
                        _buildTextFormField(
                          controller: tailleCtrl,
                          label: "Taille (cm) *",
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return "Champ requis";
                            final d = double.tryParse(v.trim());
                            if (d == null || d < 20 || d > 120) return "Taille invalide (20–120)";
                            return null;
                          },
                        ),
                      ),

                      // SECTION MERE
                      const SizedBox(height: 16),
                      _sectionTitle(context, "Section 2 — Renseignements sur la mère"),
                      _rowTwo(
                        _buildTextFormField(controller: nomMereCtrl, label: "Nom *", validator: _required),
                        _buildTextFormField(controller: prenomMereCtrl, label: "Prénom(s) *", validator: _required),
                      ),
                      _buildTextFormField(controller: nomJeuneFilleCtrl, label: "Nom de jeune fille (facultatif)"),
                      _rowTwo(
                        BoutonDate(
                          key: const ValueKey("dateNaissanceMere"),
                          label: "Date de naissance *",
                          selectedDate: dateNaissanceMere,
                          onSelect: (d) => setState(() => dateNaissanceMere = d),
                        ),
                        _buildTextFormField(controller: lieuNaissanceMereCtrl, label: "Lieu de naissance *", validator: _required),
                      ),
                      _rowTwo(
                        _buildTextFormField(controller: domicileMereCtrl, label: "Domicile *", validator: _required),
                        _buildTextFormField(controller: dureeResidenceMereCtrl, label: "Durée de résidence *", validator: _required),
                      ),
                      _rowTwo(
                        _buildTextFormField(controller: professionMereCtrl, label: "Profession *", validator: _required),
                        _buildTextFormField(controller: telephoneMereCtrl, label: "Téléphone *", validator: _required),
                      ),
                      _rowTwo(
                        DropdownButtonFormField<String>(
                          value: situationMatrimoniale,
                          decoration: const InputDecoration(labelText: "Situation matrimoniale *"),
                          items: const [
                            DropdownMenuItem(value: 'celibataire', child: Text('Célibataire')),
                            DropdownMenuItem(value: 'mariee', child: Text('Mariée')),
                            DropdownMenuItem(value: 'divorcee', child: Text('Divorcée')),
                            DropdownMenuItem(value: 'veuve', child: Text('Veuve')),
                          ],
                          onChanged: (v) => setState(() => situationMatrimoniale = v ?? 'celibataire'),
                          validator: _required,
                        ),
                        DropdownButtonFormField<String>(
                          value: niveauScolaireMere,
                          decoration: const InputDecoration(labelText: "Niveau scolaire *"),
                          items: const [
                            DropdownMenuItem(value: 'primaire', child: Text('Primaire')),
                            DropdownMenuItem(value: 'secondaire', child: Text('Secondaire')),
                            DropdownMenuItem(value: 'superieur', child: Text('Supérieur')),
                            DropdownMenuItem(value: 'autre', child: Text('Autre')),
                          ],
                          onChanged: (v) => setState(() => niveauScolaireMere = v ?? 'primaire'),
                          validator: _required,
                        ),
                      ),
                      if (niveauScolaireMere == 'autre')
                        _buildTextFormField(controller: autreNiveauScolaireCtrl, label: "Préciser le niveau *", validator: _required),
                      _rowTwo(
                        _buildTextFormField(controller: nationaliteMereCtrl, label: "Nationalité *", validator: _required),
                        _buildTextFormField(controller: numeroCniMereCtrl, label: "Numéro CNI *", validator: _required),
                      ),
                      _rowTwo(
                        _buildTextFormField(
                          controller: nombreEnfantsVivantsCtrl,
                          label: "Nombre d'enfants vivants *",
                          keyboardType: TextInputType.number,
                          validator: _required,
                        ),
                        _buildTextFormField(
                          controller: nombreDecesFoetalCtrl,
                          label: "Nombre de décès fœtal *",
                          keyboardType: TextInputType.number,
                          validator: _required,
                        ),
                      ),
                      BoutonDate(
                        key: const ValueKey("dateDernierDecesEnfant"),
                        label: "Date du dernier décès (si applicable)",
                        selectedDate: dateDernierDecesEnfant,
                        onSelect: (d) => setState(() => dateDernierDecesEnfant = d),
                      ),

                      // SECTION PERE
                      const SizedBox(height: 16),
                      _sectionTitle(context, "Section 3 — Renseignements sur le père"),
                      _rowTwo(
                        _buildTextFormField(controller: nomPereCtrl, label: "Nom *", validator: _required),
                        _buildTextFormField(controller: prenomPereCtrl, label: "Prénom(s) *", validator: _required),
                      ),
                      _rowTwo(
                        BoutonDate(
                          key: const ValueKey("dateNaissancePere"),
                          label: "Date de naissance *",
                          selectedDate: dateNaissancePere,
                          onSelect: (d) => setState(() => dateNaissancePere = d),
                        ),
                        _buildTextFormField(controller: lieuNaissancePereCtrl, label: "Lieu de naissance *", validator: _required),
                      ),
                      _rowTwo(
                        _buildTextFormField(controller: domicilePereCtrl, label: "Domicile *", validator: _required),
                        _buildTextFormField(controller: professionPereCtrl, label: "Profession *", validator: _required),
                      ),
                      _rowTwo(
                        _buildTextFormField(controller: telephonePereCtrl, label: "Téléphone *", validator: _required),
                        DropdownButtonFormField<String>(
                          value: niveauScolairePere,
                          decoration: const InputDecoration(labelText: "Niveau scolaire *"),
                          items: const [
                            DropdownMenuItem(value: 'primaire', child: Text('Primaire')),
                            DropdownMenuItem(value: 'secondaire', child: Text('Secondaire')),
                            DropdownMenuItem(value: 'superieur', child: Text('Supérieur')),
                            DropdownMenuItem(value: 'sans', child: Text('Sans')),
                          ],
                          onChanged: (v) => setState(() => niveauScolairePere = v ?? 'sans'),
                          validator: _required,
                        ),
                      ),
                      _rowTwo(
                        _buildTextFormField(controller: nationalitePereCtrl, label: "Nationalité *", validator: _required),
                        _buildTextFormField(controller: numeroCniPereCtrl, label: "Numéro CNI *", validator: _required),
                      ),

                      // SECTION DECLARANT
                      const SizedBox(height: 16),
                      _sectionTitle(context, "Section 4 — Renseignements sur le déclarant"),
                      _rowTwo(
                        _buildTextFormField(controller: nomDeclarantCtrl, label: "Nom *", validator: _required),
                        _buildTextFormField(controller: prenomDeclarantCtrl, label: "Prénom(s) *", validator: _required),
                      ),
                      _rowTwo(
                        DropdownButtonFormField<String>(
                          value: qualiteDeclarant,
                          decoration: const InputDecoration(labelText: "Qualité du déclarant *"),
                          items: const [
                            DropdownMenuItem(value: 'pere', child: Text('Père')),
                            DropdownMenuItem(value: 'mere', child: Text('Mère')),
                            DropdownMenuItem(value: 'personneEnCharge', child: Text("Personne en charge")),
                          ],
                          onChanged: (v) => setState(() => qualiteDeclarant = v ?? 'pere'),
                          validator: _required,
                        ),
                        _buildTextFormField(controller: telephoneDeclarantCtrl, label: "Téléphone *", validator: _required),
                      ),

                      // SECTION GEO
                      const SizedBox(height: 16),
                      _sectionTitle(context, "Section — Informations géographiques"),
                      _rowTwo(
                        _buildTextFormField(controller: regionCtrl, label: "Région *", validator: _required),
                        _buildTextFormField(controller: departementCtrl, label: "Département *", validator: _required),
                      ),
                      _rowTwo(
                        _buildTextFormField(controller: arrondissementCtrl, label: "Arrondissement *", validator: _required),
                        _buildTextFormField(controller: aireSanteCtrl, label: "Aire de santé *", validator: _required),
                      ),
                      _rowTwo(
                        _buildTextFormField(controller: formationSanitaireCtrl, label: "Formation sanitaire *", validator: _required),
                        _buildTextFormField(controller: localiteCtrl, label: "Localité *", validator: _required),
                      ),

                      // SECTION SIGNATURES ÉLECTRONIQUES
                      const SizedBox(height: 16),
                      _sectionTitle(context, "Signatures Électroniques"),
                      
                      // Signature Parent
                      Card(
                        color: Colors.blue[50],
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildTextFormField(
                                      controller: signatureParentCtrl,
                                      label: "Signature des parents *",
                                      validator: _required,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.fingerprint),
                                    label: const Text("Générer"),
                                    onPressed: _genererSignatureParent,
                                  ),
                                ],
                              ),
                              if (dateSignatureParent != null)
                                Text(
                                  "Générée le ${DateFormat('dd/MM/yyyy à HH:mm').format(dateSignatureParent!)}",
                                  style: const TextStyle(fontSize: 12, color: Colors.green),
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Signature Déclarant
                      Card(
                        color: Colors.green[50],
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildTextFormField(
                                      controller: signatureDeclarantCtrl,
                                      label: "Signature du déclarant *",
                                      validator: _required,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.fingerprint),
                                    label: const Text("Générer"),
                                    onPressed: _genererSignatureDeclarantAutomatique,
                                  ),
                                ],
                              ),
                              if (dateSignatureDeclarant != null)
                                Text(
                                  "Générée le ${DateFormat('dd/MM/yyyy à HH:mm').format(dateSignatureDeclarant!)}",
                                  style: const TextStyle(fontSize: 12, color: Colors.green),
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),
                      const Text("* Champs obligatoires",
                          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.red)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.save),
                              label: const Text("Valider la déclaration"),
                              onPressed: enregistrerNaissance,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.close),
                              label: const Text("Annuler"),
                              onPressed: toggleFormulaire,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Widget pour construire une carte de naissance
  Widget _buildNaissanceCard(Map<String, dynamic> naissance, bool decede, String id) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  decede ? Icons.heart_broken : Icons.favorite,
                  color: decede ? Colors.red : Colors.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "${naissance['prenom_enfant'] ?? ''} ${naissance['nom_enfant'] ?? ''}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  backgroundColor: naissance['sexe'] == 'feminin' ? Colors.pink[100] : Colors.blue[100],
                  label: Text(_labelSexe(naissance['sexe']?.toString())),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "Né(e) le ${naissance['date_naissance'] != null
                  ? DateFormat('dd/MM/yyyy').format(DateTime.parse(naissance['date_naissance']))
                  : 'Date inconnue'} à ${naissance['heure_naissance'] ?? 'Heure inconnue'}",
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Lieu: ${naissance['lieu_naissance'] ?? 'Non renseigné'}",
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Chip(
                  label: Text(_labelType(naissance['type_naissance']?.toString())),
                  backgroundColor: Colors.blue[100],
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text("Rang: ${naissance['rang_naissance'] ?? '1'}"),
                  backgroundColor: Colors.green[100],
                ),
                if (naissance['poids_kg'] != null) ...[
                  const SizedBox(width: 8),
                  Chip(
                    label: Text("${naissance['poids_kg']} kg"),
                    backgroundColor: Colors.orange[100],
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Mère: ${naissance['prenom_mere']} ${naissance['nom_mere']}",
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  "Père: ${naissance['prenom_pere']} ${naissance['nom_pere']}",
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!decede)
                  IconButton(
                    icon: const Icon(Icons.heart_broken),
                    tooltip: "Déclarer un décès",
                    onPressed: () => _ouvrirDialogDeces(id),
                  ),
                IconButton(
                  icon: const Icon(Icons.visibility),
                  tooltip: "Voir les détails",
                  onPressed: () => _ouvrirDetailsNaissance(naissance),
                ),
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf),
                  tooltip: "Exporter en PDF",
                  onPressed: () => _exporterDeclarationPDF(naissance),
                ),
                IconButton(
                  icon: const Icon(Icons.archive),
                  tooltip: "Archiver",
                  onPressed: () => _archiverNaissance(id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Calcul des statistiques
  Map<String, int> _calculerStatistiques() {
    int total = naissances.length;
    int garcons = naissances.where((n) => n['sexe'] == 'masculin').length;
    int filles = naissances.where((n) => n['sexe'] == 'feminin').length;
    int decedes = decesDeclares.length;

    return {
      'total': total,
      'garcons': garcons,
      'filles': filles,
      'decedes': decedes,
    };
  }

  // Widget pour les cartes de statistiques
  Widget _buildStatCard(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Colors.blue),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  String? _required(String? v) {
    if (v == null || v.trim().isEmpty) return "Champ requis";
    return null;
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _rowTwo(Widget left, Widget right) {
    return Row(
      children: [
        Expanded(child: Padding(padding: const EdgeInsets.only(right: 8), child: left)),
        Expanded(child: Padding(padding: const EdgeInsets.only(left: 8), child: right)),
      ],
    );
  }

  @override
  void dispose() {
    animController.dispose();
    for (final c in [
      nomEnfantCtrl, prenomEnfantCtrl, lieuNaissanceCtrl, rangNaissanceCtrl,
      poidsCtrl, tailleCtrl, autreAssistantCtrl, nomMereCtrl, prenomMereCtrl,
      nomJeuneFilleCtrl, lieuNaissanceMereCtrl, domicileMereCtrl, dureeResidenceMereCtrl,
      professionMereCtrl, telephoneMereCtrl, autreNiveauScolaireCtrl, nationaliteMereCtrl,
      numeroCniMereCtrl, nombreEnfantsVivantsCtrl, nombreDecesFoetalCtrl, nomPereCtrl,
      prenomPereCtrl, lieuNaissancePereCtrl, domicilePereCtrl, professionPereCtrl,
      telephonePereCtrl, nationalitePereCtrl, numeroCniPereCtrl, nomDeclarantCtrl,
      prenomDeclarantCtrl, telephoneDeclarantCtrl, regionCtrl, departementCtrl,
      arrondissementCtrl, aireSanteCtrl, formationSanitaireCtrl, localiteCtrl,
      signatureParentCtrl, signatureDeclarantCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }
}