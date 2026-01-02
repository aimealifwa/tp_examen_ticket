import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../constants.dart';
import '../main.dart';
import 'reservation_screen.dart';

class Ticket {
  final String id;
  final String passenger;
  final String departure;
  final String arrival;
  final String time;
  final String price;
  final String status;
  final DateTime dateAchat;

  Ticket({
    required this.id,
    required this.passenger,
    required this.departure,
    required this.arrival,
    required this.time,
    required this.price,
    required this.status,
    required this.dateAchat,
  });
}

class TicketsListScreen extends StatefulWidget {
  const TicketsListScreen({super.key});

  @override
  State<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends State<TicketsListScreen> {
  List<Ticket> _tickets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyTickets();
  }

  // Récupère les tickets avec les détails du trajet (Jointure SQL)
  Future<void> _fetchMyTickets() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final List<dynamic> response = await supabase
          .from('tickets')
          .select('''
            id,
            nom,
            date_achat,
            trajets (
              depart,
              arrivee,
              prix,
              heure_depart
            )
          ''')
          .eq('profil_id', user.id)
          .order('date_achat', ascending: false);

      setState(() {
        _tickets = response.map((data) {
          final trajet = data['trajets'];
          final DateTime dateAchat = DateTime.parse(data['date_achat']);
          
          // Logique simple pour le statut : expiré si acheté il y a plus de 24h
          final isExpired = DateTime.now().difference(dateAchat).inHours > 24;

          return Ticket(
            id: data['id'].toString().padLeft(4, '0'),
            passenger: data['nom'] ?? 'Inconnu',
            departure: trajet['depart'] ?? '',
            arrival: trajet['arrivee'] ?? '',
            time: trajet['heure_depart'] ?? '',
            price: '${trajet['prix']}\$',
            dateAchat: dateAchat,
            status: isExpired ? 'EXPIRÉ' : 'EN COURS',
          );
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erreur fetch tickets: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: backgroundGradient),
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 60, bottom: 20),
              child: Text('SAFARI', style: safariTitleStyle),
            ),
            
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: whiteColor))
                  : _tickets.isEmpty
                      ? const Center(child: Text('Aucun ticket trouvé', style: TextStyle(color: whiteColor)))
                      : PageView.builder(
                          itemCount: _tickets.length,
                          controller: PageController(viewportFraction: 0.85),
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 20),
                              child: _TicketCard(ticket: _tickets[index]),
                            );
                          },
                        ),
            ),
            
            const Padding(
              padding: EdgeInsets.only(bottom: 20.0),
              child: Text(
                'Il faut swiper la carte pour voir un autre ticket!',
                style: TextStyle(color: whiteColor, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: accentColor,
        unselectedItemColor: primaryColor,
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const ReservationScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.confirmation_number), label: 'Tickets'),
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final Ticket ticket;
  const _TicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Header du ticket (Villes)
            Container(
              padding: const EdgeInsets.all(20),
              color: primaryColor.withOpacity(0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildRouteInfo(ticket.departure, 'Départ'),
                  const Icon(Icons.swap_horiz, color: primaryColor),
                  _buildRouteInfo(ticket.arrival, 'Arrivée'),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildRowDetail('Ticket N°', ticket.id, 'Passager', ticket.passenger),
                  const SizedBox(height: 20),
                  _buildRowDetail('Heure', ticket.time, 'Total payé', ticket.price),
                  const Divider(height: 40),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      QrImageView(
                        data: 'TICKET_${ticket.id}_${ticket.passenger}',
                        version: QrVersions.auto,
                        size: 80.0,
                        gapless: false,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('STATUT', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          Text(
                            ticket.status,
                            style: TextStyle(
                              color: ticket.status == 'EN COURS' ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteInfo(String city, String label) {
    return Column(
      crossAxisAlignment: city == ticket.departure ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(city, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildRowDetail(String L1, String V1, String L2, String V2) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: _buildSimpleDetail(L1, V1)),
        Expanded(child: _buildSimpleDetail(L2, V2, alignEnd: true)),
      ],
    );
  }

  Widget _buildSimpleDetail(String label, String value, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
      ],
    );
  }
}