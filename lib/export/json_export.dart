// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:convert';
// ignore: deprecated_member_use
import 'dart:html' as html;
import 'package:intl/intl.dart';
import 'package:crypto/crypto.dart'; // 🔐 pour générer le hash SHA256

class NDXExport {
  /// Fonction principale pour exporter un fichier `.ndx` structuré
  static void exporterNDX(List<Map<String, dynamic>> actes) {
    // 1. 📅 On récupère la date et l’heure actuelles
    final now = DateTime.now();

    // 2. 🏷️ On crée un horodatage pour nommer le fichier
    final stamp = DateFormat('yyyyMMdd_HHmm').format(now);
    final fileName = 'export_naissance_$stamp.ndx';

    // 3. 📦 On encode les actes en JSON pour calculer un hash
    final actesEncoded = jsonEncode(actes);

    // 4. 🔐 On calcule le hash SHA256 du contenu
    final hash = sha256.convert(utf8.encode(actesEncoded)).toString();

    // 5. 📘 On crée la structure finale du fichier `.ndx`
    final data = {
      "type": "naissance.ndx",                        // 🏷️ Type de fichier
      "version": "1.0",                               // 📌 Version du format
      "centre": "Hôpital Central de Soa",             // 🏥 Institution émettrice
      "date_export": now.toIso8601String(),           // ⏱️ Horodatage ISO
      "nombre_actes": actes.length,                   // 📊 Statistiques
      "signature": "SHA256:$hash",                    // 🔐 Signature d’intégrité
      "tampon": "🇨🇲 Système hospitalier certifié",     // 📎 Tampon logique
      "actes": actes                                   // 📄 Données exportées
    };

    // 6. 🎨 On convertit le JSON avec indentation pour lisibilité humaine
    final content = const JsonEncoder.withIndent('  ').convert(data);

    // 7. 💾 On crée un Blob contenant le JSON au format 'application/json'
    final blob = html.Blob([content], 'application/json');

    // 8. 🔗 On crée une URL temporaire pointant vers ce Blob
    final url = html.Url.createObjectUrlFromBlob(blob);

    // 9. 📥 On déclenche le téléchargement en injectant un lien invisible
    final link = html.AnchorElement(href: url)
      ..setAttribute("download", fileName)
      ..style.display = 'none';
    html.document.body?.append(link);
    link.click();
    link.remove();

    // 10. 🚿 On nettoie l’URL temporaire après téléchargement
    html.Url.revokeObjectUrl(url);
  }
}
