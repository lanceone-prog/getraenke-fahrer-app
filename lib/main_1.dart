import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/import_export_screen.dart';
import 'screens/pc_transfer_screen.dart';
import 'screens/settings_screen.dart';
import 'services/cloud_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await Firebase.initializeApp(); } catch (e) { debugPrint('Firebase nicht konfiguriert: $e'); }
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override Widget build(BuildContext context) {
    return MaterialApp(title: 'Meine App - Import / Export', theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue)), home: const MainNavigation(), debugShowCheckedModeBanner: false);
  }
}
class MainNavigation extends StatefulWidget { const MainNavigation({super.key}); @override State<MainNavigation> createState() => _MainNavigationState(); }
class _MainNavigationState extends State<MainNavigation> {
  int _index = 0; final CloudService _cloud = CloudService(); late final List<Widget> _pages;
  @override void initState() { super.initState(); _pages = [ImportExportScreen(cloud: _cloud), const PcTransferScreen(), SettingsScreen(cloud: _cloud)]; }
  @override Widget build(BuildContext context) {
    return Scaffold(body: _pages[_index], bottomNavigationBar: NavigationBar(selectedIndex: _index, onDestinationSelected: (i) => setState(() => _index = i), destinations: const [NavigationDestination(icon: Icon(Icons.cloud_sync), label: 'Cloud'), NavigationDestination(icon: Icon(Icons.computer), label: 'Windows-PC'), NavigationDestination(icon: Icon(Icons.settings), label: 'Einstellungen')]));
  }
}
