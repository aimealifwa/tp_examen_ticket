import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants.dart';
import '../main.dart';
import '../widgets/profile_button.dart';
import 'tickets_list_screen.dart';
import 'payment_screen.dart';

class ReservationScreen extends StatefulWidget {
  const ReservationScreen({super.key});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  // Données dynamiques venant de la DB
  List<Map<String, dynamic>> _availableTrajets = [];
  Map<String, dynamic>? _selectedTrajet;

  final _passengerController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrajets();
  }

  // 1. Charge les trajets depuis la table SQL 'trajets'
  Future<void> _loadTrajets() async {
    try {
      final data = await supabase
          .from('trajets')
          .select('id, depart, arrivee, prix, heure_depart');

      setState(() {
        _availableTrajets = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erreur lors du chargement des trajets: $e');
      setState(() => _isLoading = false);
    }
  }

  // 2. Logique de validation et passage au paiement (MISE À JOUR DEMANDÉE)
  void _proceedToPayment() {
    if (_selectedTrajet == null || _passengerController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          trajetId:
              _selectedTrajet!['id'], // Assurez-vous que l'ID existe en DB
          price: (_selectedTrajet!['prix'] as num).toDouble(),
          passengerName: _passengerController.text.trim(),
          departureDate: _selectedDate,
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2026),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: backgroundGradient),
        child: Column(
          children: [
            // Header avec Titre et Bouton Profil
            Padding(
              padding: const EdgeInsets.only(
                top: 60,
                left: 20,
                right: 20,
                bottom: 20,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('SAFARI', style: safariTitleStyle),
                  const ProfileButton(),
                ],
              ),
            ),

            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: const BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'Réservation',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 25),

                            // Sélection du trajet
                            const Text(
                              'Choisir un trajet',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<Map<String, dynamic>>(
                              decoration: safariInputDecoration.copyWith(
                                hintText: 'Sélectionnez votre voyage',
                                prefixIcon: const Icon(Icons.directions_bus),
                              ),
                              value: _selectedTrajet,
                              items: _availableTrajets.map((trajet) {
                                return DropdownMenuItem<Map<String, dynamic>>(
                                  value: trajet,
                                  child: Text(
                                    '${trajet['depart']} ➔ ${trajet['arrivee']} (${trajet['heure_depart']})',
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => _selectedTrajet = value);
                              },
                            ),

                            const SizedBox(height: 20),

                            // Date de voyage
                            const Text(
                              'Date de voyage',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () => _selectDate(context),
                              child: AbsorbPointer(
                                child: TextField(
                                  decoration: safariInputDecoration.copyWith(
                                    prefixIcon: const Icon(
                                      Icons.calendar_today,
                                    ),
                                    labelText: DateFormat(
                                      'dd MMMM yyyy',
                                    ).format(_selectedDate),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Nom du passager
                            const Text(
                              'Nom du passager',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _passengerController,
                              decoration: safariInputDecoration.copyWith(
                                hintText: 'Nom complet du voyageur',
                                prefixIcon: const Icon(Icons.person_outline),
                              ),
                            ),

                            const SizedBox(height: 30),

                            // Résumé du prix
                            if (_selectedTrajet != null)
                              Container(
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Total à payer :',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    Text(
                                      '${_selectedTrajet!['prix']} \$',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            const SizedBox(height: 30),

                            // Bouton Achat
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _proceedToPayment,
                                style: primaryButtonStyle(),
                                child: const Text(
                                  'ACHETER LE TICKET',
                                  style: TextStyle(
                                    fontSize: 18,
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
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: accentColor,
        onTap: (index) {
          if (index == 1) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const TicketsListScreen(),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number),
            label: 'Réservation',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Mes Billets',
          ),
        ],
      ),
    );
  }
}
