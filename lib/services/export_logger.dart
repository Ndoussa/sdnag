import 'package:shared_preferences/shared_preferences.dart';

class ExportLogger {
  static const String _cleHistorique = 'historique_exportations';

  /// Ajoute un nouvel enregistrement
  static Future<void> ajouter(String type, int nombre) async {
    final prefs = await SharedPreferences.getInstance();
    final liste = prefs.getStringList(_cleHistorique) ?? [];

    final date = DateTime.now().toIso8601String();
    final ligne = "[$type] $nombre acte(s) exporté(s) le $date";

    liste.insert(0, ligne);
    if (liste.length > 30) liste.removeLast(); // limite à 30 entrées

    await prefs.setStringList(_cleHistorique, liste);
  }

  /// Récupère la liste des exports
  static Future<List<String>> recuperer() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_cleHistorique) ?? [];
  }

  /// Réinitialise l’historique
  static Future<void> effacer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cleHistorique);
  }
}
