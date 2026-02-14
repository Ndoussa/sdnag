import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // ← 💡 Pour la date en français
import 'package:flutter_localizations/flutter_localizations.dart'; // ← 🔤 Pour activer la localisation Flutter

import 'package:sdnag/ui/login_page_web.dart';
import 'package:sdnag/config/theme_config.dart';
import 'package:sdnag/database/local_db_helper_web.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🌐 Initialiser la base Sembast pour le Web
  await LocalDBHelperWeb.init();

  // 🌍 Charger les formats de date en français
  await initializeDateFormatting('fr_FR', null);

  runApp(const NaissanceApp());
}

class NaissanceApp extends StatelessWidget {
  const NaissanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Déclaration Naissances",
      debugShowCheckedModeBanner: false,
      theme: ThemeConfig.getTheme(),

      // 🌍 Configuration des langues supportées
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // 🧑‍💼 Interface web de connexion
      home: const LoginWeb(),
    );
  }
}
