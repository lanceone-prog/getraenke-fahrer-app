import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/tour_provider.dart';
import 'providers/pfand_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/fertige_auftraege_screen.dart';
import 'screens/ladeliste_screen.dart';
import 'screens/login_screen.dart';
import 'screens/tagesabschluss_screen.dart';
import 'screens/tour_liste_screen.dart';
import 'services/fahrer_verwaltung_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Erstelle Test-Fahrer beim App-Start, falls sie nicht existieren (non-blocking)
  _initializeTestFahrer();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TourProvider()..initFromLocalDb()),
        ChangeNotifierProvider(create: (_) => PfandProvider()..load()),
      ],
      child: const GetraenkeZustellungApp(),
    ),
  );
}

/// Erstelle Test-Fahrer in der Datenbank, falls sie nicht existieren
Future<void> _initializeTestFahrer() async {
  final fahrerVerwaltung = FahrerVerwaltungService();
  
  final testFahrer = [
    {'nummer': '4000', 'name': 'Test-Fahrer 1', 'telefon': '0123456789'},
    {'nummer': '4700', 'name': 'Test-Fahrer 2', 'telefon': '0987654321'},
    {'nummer': '6000', 'name': 'Test-Fahrer 3', 'telefon': '0555666777'},
  ];
  
  for (final fahrer in testFahrer) {
    final existing = await fahrerVerwaltung.getFahrerByNummer(fahrer['nummer']!);
    if (existing == null) {
      // Fahrer existiert noch nicht → erstelle ihn
      try {
        await fahrerVerwaltung.addFahrer(
          FahrerData(
            nummer: fahrer['nummer']!,
            name: fahrer['name']!,
            telefon: fahrer['telefon']!,
            erstelltAm: DateTime.now(),
            aktualisiertAm: DateTime.now(),
          ),
          '1111', // PIN: 1111 für alle Test-Fahrer
        );
        print('✅ Test-Fahrer ${fahrer['nummer']} erstellt');
      } catch (e) {
        print('⚠️ Fehler beim Erstellen von Fahrer ${fahrer['nummer']}: $e');
      }
    }
  }
}

class GetraenkeZustellungApp extends StatelessWidget {
  const GetraenkeZustellungApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TourProvider>();

    return MaterialApp(
      title: 'Getränke-Zustellung',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
        scaffoldBackgroundColor: provider.highContrast ? Colors.white : Colors.grey.shade100,
      ),
      routes: {
        '/tour_liste': (_) => const TourListeScreen(),
        '/ladeliste': (_) => const LadelisteScreen(),
        '/fertige_auftraege': (_) => const FertigeAuftraegeScreen(),
        '/tagesabschluss': (_) => const TagesabschlussScreen(),
      },
      home: provider.isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : (provider.aktuelleTour == null ? const LoginScreen() : const DashboardScreen()),
    );
  }
}

