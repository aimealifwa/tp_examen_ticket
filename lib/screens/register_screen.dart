import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants.dart';
import '../main.dart';
import 'reservation_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _signUp() async {
    setState(() => _isLoading = true);

    try {
      // Création d'un nouvel utilisateur Supabase [cite: 9]
      await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Si l'inscription réussit, naviguer vers l'écran de réservation
      if (mounted) {
        // Optionnel: vous pouvez demander la confirmation d'email avant la navigation
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const ReservationScreen()),
          (route) => false,
        );
      }
    } on AuthException catch (e) {
      _showErrorDialog(e.message);
    } catch (e) {
      _showErrorDialog('Erreur inattendue: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showErrorDialog(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Erreur d\'inscription: $message')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: whiteColor),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: backgroundGradient),
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text('SAFARI', style: safariTitleStyle),
                const SizedBox(height: 50),

                // Champs Email
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: safariInputDecoration.copyWith(
                    hintText: 'Email',
                    prefixIcon: const Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 20),

                // Champs Mot de passe
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: safariInputDecoration.copyWith(
                    hintText: 'Mot de passe',
                    prefixIcon: const Icon(Icons.lock),
                  ),
                ),
                const SizedBox(height: 30),

                // Bouton de création de compte
                _isLoading
                    ? const CircularProgressIndicator(color: whiteColor)
                    : ElevatedButton(
                        onPressed: _signUp,
                        style: primaryButtonStyle(),
                        child: const Text(
                          'CRÉEZ UN COMPTE',
                          style: TextStyle(fontSize: 18, color: whiteColor),
                        ),
                      ),
                const SizedBox(height: 20),

                // Lien vers la connexion
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    "CONNECTEZ-VOUS",
                    style: TextStyle(color: whiteColor, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}