import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../constants.dart';
import 'reservation_screen.dart'; // Naviguer vers l'écran de réservation/accueil

class TicketConfirmationScreen extends StatelessWidget {
  const TicketConfirmationScreen({super.key});

  // Données de ticket simulées (à remplacer par des données réelles de la DB)
  final String ticketNumber = '0001';
  final String passengerName = 'AIME ALIFWA MMMM';
  final String departureCity = 'BUNIA';
  final String arrivalCity = 'BUNIA';
  final String departureTime = '10:00';
  final String totalPaid = '20\$';
  final String status = 'EN COURS';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: backgroundGradient),
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('SAFARI', style: safariTitleStyle),
              const SizedBox(height: 40),

              // Carte du Ticket (Basée sur Page 2)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$departureCity\nDépart', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('$arrivalCity\nArrivée', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(height: 30),

                    _buildDetail('Ticket N°', ticketNumber),
                    _buildDetail('Passager', passengerName),
                    _buildDetail('Heure de départ', departureTime),
                    _buildDetail('Total payé', totalPaid),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // QR Code Simulé
                        QrImageView(
                          data: 'TicketID:$ticketNumber|User:${passengerName}',
                          version: QrVersions.auto,
                          size: 100.0,
                        ),
                        
                        // Statut du ticket [cite: 37]
                        Text(
                          status,
                          style: TextStyle(
                            color: status == 'EN COURS' ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              
              // Bouton pour revenir à l'accueil
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const ReservationScreen()),
                    (Route<dynamic> route) => false,
                  );
                },
                style: primaryButtonStyle(),
                child: const Text('RETOUR À L\'ACCUEIL', style: TextStyle(fontSize: 18, color: whiteColor)),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // Widget helper pour les détails du ticket
  Widget _buildDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}