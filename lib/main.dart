import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants.dart';
import 'screens/login_screen.dart'; 
import 'screens/reservation_screen.dart'; 


const String supabaseUrl = 'https://ttarhedhmbzdmqdlhepn.supabase.co'; 
const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InR0YXJoZWRobWJ6ZG1xZGxoZXBuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjUzNzE4NjksImV4cCI6MjA4MDk0Nzg2OX0.hCtX9knF96wyctFDOXd7HUin7KyAq-dJHcuM8FqY0OI';

final supabase = Supabase.instance.client;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const BusTicketApp());
}

class BusTicketApp extends StatelessWidget {
  const BusTicketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAFARI - Bus Ticket',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: primaryColor,
        scaffoldBackgroundColor: Colors.transparent, 
        fontFamily: 'Arial', 
        useMaterial3: true,
      ),
      home: supabase.auth.currentUser == null 
          ? const LoginScreen()
          : const ReservationScreen(), 
    );
  }
}