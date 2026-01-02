import 'package:flutter/material.dart';
import '../constants.dart';
import '../main.dart';
import 'tickets_list_screen.dart';

class PaymentScreen extends StatefulWidget {
  final int trajetId;
  final double price;
  final String passengerName;
  final DateTime departureDate;

  const PaymentScreen({
    super.key,
    required this.trajetId,
    required this.price,
    required this.passengerName,
    required this.departureDate,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  bool _isProcessing = false;

  // LOGIQUE DE VALIDATION ET ENREGISTREMENT
  Future<void> _validerAchat() async {
    // 1. Vérification du numéro de téléphone
    if (_phoneController.text.isEmpty) {
      _showError('Veuillez saisir votre numéro de téléphone.');
      return;
    }

    // 2. Vérification du Code PIN (Simulation de sécurité Mobile Money)
    if (_pinController.text.length < 4) {
      _showError('Code PIN invalide (4 chiffres requis pour valider)');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final userId = supabase.auth.currentUser!.id;

      // 3. ÉTAPE 1 : Insertion dans la table 'tickets'
      final ticketResponse = await supabase
          .from('tickets')
          .insert({
            'profil_id': userId,
            'trajet_id': widget.trajetId,
            'nom': widget.passengerName, // Nom du passager transmis
          })
          .select()
          .single();

      // 4. ÉTAPE 2 : Insertion dans la table 'paiements'
      await supabase.from('paiements').insert({
        'ticket_id': ticketResponse['id'],
        'montant': widget.price,
      });

      // Simulation du délai de traitement bancaire
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Paiement réussi ! Bon voyage.'),
            backgroundColor: Colors.green,
          ),
        );

        // Retour à la liste des tickets
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const TicketsListScreen()),
          (route) => route.isFirst,
        );
      }
    } catch (e) {
      _showError('Erreur lors du paiement: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Paiement Mobile Money',
          style: TextStyle(color: whiteColor),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: whiteColor),
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(gradient: backgroundGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            children: [
              const Text('SAFARI', style: safariTitleStyle),
              const SizedBox(height: 30),

              // CARTE DE PAIEMENT
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Validation de la transaction",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const Divider(height: 30),

                    // Champ Téléphone
                    const Text(
                      "Numéro Mobile Money",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: safariInputDecoration.copyWith(
                        hintText: '08XXXXXXXX',
                        prefixIcon: const Icon(Icons.phone_android),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Champ Code PIN
                    const Text(
                      "Code PIN (Secret)",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _pinController,
                      obscureText: true, // Cache les chiffres
                      keyboardType: TextInputType.number,
                      maxLength: 4, // Limite à 4 chiffres
                      decoration: safariInputDecoration.copyWith(
                        hintText: '****',
                        prefixIcon: const Icon(Icons.lock_person),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Résumé du prix
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total à débiter :"),
                          Text(
                            "${widget.price} \$",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // BOUTON CONFIRMER
              _isProcessing
                  ? const CircularProgressIndicator(color: whiteColor)
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _validerAchat,
                        style: primaryButtonStyle(),
                        child: const Text(
                          'PAYER MAINTENANT',
                          style: TextStyle(
                            color: whiteColor,
                            fontWeight: FontWeight.bold,
                          ),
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
