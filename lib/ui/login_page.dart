/*import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_hopital.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final codeController = TextEditingController();
  String? error;

  /// Méthode déclenchée au clic sur "Se connecter"
 void seConnecter() async {
  final code = codeController.text.trim();

  // 🛑 Vérification si champ vide
  if (code.isEmpty) {
    setState(() => error = 'Veuillez entrer un code d’authentification.');
    return;
  }

  // 🔐 Vérification auprès de la base
  final ok = await AuthService.verifierCode(code);

  if (!mounted) return;

  if (ok) {
    // ✅ Connexion réussie
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeHopital()),
    );
  } else {
    // ❌ Code incorrect → 2 retours : TextField + SnackBar
    setState(() => error = 'Code non existant ou non validé.');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Ce code n’existe pas dans la base."),
        backgroundColor: Colors.redAccent,
        duration: Duration(seconds: 3),
      ),
    );
  }
}


  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Connexion Établissement")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Code d’accès fourni par la mairie",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: codeController,
                  decoration: InputDecoration(
                    labelText: "Code institution",
                    errorText: error,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: seConnecter,
                  icon: const Icon(Icons.login),
                  label: const Text("Se connecter"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}*/
