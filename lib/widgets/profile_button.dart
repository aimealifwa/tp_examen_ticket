import 'package:flutter/material.dart';
import '../main.dart';
import '../constants.dart';
import '../screens/profile_screen.dart'; // Écran de profil
import '../screens/login_screen.dart'; // Écran d'authentification

class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  // Fonction pour afficher le BottomSheet [cite: 12]
  void _showProfileSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              // Option 1: Accéder à l'écran de profil [cite: 12]
              ListTile(
                leading: const Icon(Icons.account_circle),
                title: const Text('Mon Profil'),
                onTap: () {
                  Navigator.pop(bc); // Fermer le bottomSheet
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                },
              ),
              // Option 2: Se déconnecter et revenir à l'écran d'authentification [cite: 12]
              ListTile(
                leading: const Icon(Icons.logout, color: accentColor),
                title: const Text('Déconnexion', style: TextStyle(color: accentColor)),
                onTap: () async {
                  await supabase.auth.signOut(); // Déconnexion Supabase
                  if (bc.mounted) {
                    Navigator.pop(bc); // Fermer le bottomSheet
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (Route<dynamic> route) => false,
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Récupérer l'URL de la photo de profil (simulée ou réelle)
    // Ici, nous simulons l'URL stockée dans Supabase User Metadata ou un profil DB
    String? avatarUrl = supabase.auth.currentUser?.userMetadata?['avatar_url'];

    return GestureDetector(
      onTap: () => _showProfileSheet(context), // Clic ouvre le bottomSheet [cite: 12]
      child: CircleAvatar( // Circular Avatar [cite: 11]
        radius: 20,
        backgroundColor: accentColor,
        backgroundImage: avatarUrl != null
            ? NetworkImage(avatarUrl) as ImageProvider
            : const AssetImage('assets/default_avatar.png'), // Mettez une image par défaut
        child: avatarUrl == null
            ? const Icon(Icons.person, color: whiteColor, size: 25)
            : null,
      ),
    );
  }
}