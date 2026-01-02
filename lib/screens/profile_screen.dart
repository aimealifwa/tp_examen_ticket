import 'dart:io';
import 'package:flutter/foundation.dart'; // 
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../constants.dart';
import '../main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  String _email = '';
  String? _avatarUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _email = user.email ?? '');

    try {
      final response = await supabase
          .from('profils')
          .select('nom, adresse, photo_url')
          .eq('id', user.id)
          .single();

      _nameController.text = response['nom'] ?? '';
      _addressController.text = response['adresse'] ?? '';
      _avatarUrl = response['photo_url'];

      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Erreur de chargement: $e');
    }
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      await supabase
          .from('profils')
          .update({
            'nom': _nameController.text.trim(),
            'adresse': _addressController.text.trim(),
          })
          .eq('id', user.id);

      _showSuccessDialog('Profil mis à jour !');
    } catch (e) {
      _showErrorDialog('Erreur de mise à jour: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // NOUVELLE VERSION COMPATIBLE WEB ET MOBILE
  Future<void> _changeAvatar() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() => _isLoading = true);

      try {
        final String userId = supabase.auth.currentUser!.id;
        final fileName =
            '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';

        // RÉSOLUTION DU PROBLÈME : Lecture des octets (bytes)
        final Uint8List fileBytes = await pickedFile.readAsBytes();
        final String mimeType = pickedFile.mimeType ?? 'image/jpeg';

        // 1. Upload dans le bucket 'avatars' avec uploadBinary
        await supabase.storage
            .from('avatars')
            .uploadBinary(
              fileName,
              fileBytes,
              fileOptions: FileOptions(upsert: true, contentType: mimeType),
            );

        // 2. Récupération de l'URL publique
        final String publicUrl = supabase.storage
            .from('avatars')
            .getPublicUrl(fileName);

        // 3. Mise à jour de la table 'profils'
        await supabase
            .from('profils')
            .update({'photo_url': publicUrl})
            .eq('id', userId);

        setState(() {
          _avatarUrl = publicUrl;
        });

        _showSuccessDialog('Photo de profil mise à jour !');
      } catch (e) {
        _showErrorDialog('Erreur de téléchargement: $e');
        debugPrint(e.toString());
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _showSuccessDialog(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  void _showErrorDialog(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil', style: TextStyle(color: whiteColor)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: whiteColor),
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(gradient: backgroundGradient),
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: _avatarUrl != null
                        ? NetworkImage(_avatarUrl!)
                        : null,
                    child: _avatarUrl == null
                        ? const Icon(
                            Icons.person,
                            size: 60,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: accentColor,
                    child: IconButton(
                      icon: const Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: whiteColor,
                      ),
                      onPressed: _isLoading ? null : _changeAvatar,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              TextField(
                controller: TextEditingController(text: _email),
                readOnly: true,
                style: const TextStyle(color: Colors.grey),
                decoration: safariInputDecoration.copyWith(
                  labelText: 'E-mail',
                  prefixIcon: const Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                decoration: safariInputDecoration.copyWith(
                  labelText: 'Nom',
                  prefixIcon: const Icon(Icons.badge),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _addressController,
                decoration: safariInputDecoration.copyWith(
                  labelText: 'Adresse',
                  prefixIcon: const Icon(Icons.location_on),
                ),
              ),
              const SizedBox(height: 40),
              _isLoading
                  ? const CircularProgressIndicator(color: whiteColor)
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _updateProfile,
                        style: primaryButtonStyle(),
                        child: const Text(
                          'ENREGISTRER',
                          style: TextStyle(fontSize: 18, color: whiteColor),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
