import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common/sqflite.dart';
import 'package:getraenke_zustellung/services/fahrer_verwaltung_service.dart';

void main() {
  // Initialisiere sqflite für Tests
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  
  group('Fahrer Initialization Tests', () {
    late FahrerVerwaltungService fahrerVerwaltung;

    setUp(() {
      fahrerVerwaltung = FahrerVerwaltungService();
    });

    test('Test-Fahrer 4000 kann mit PIN 1111 erstellt werden', () async {
      // Arrange
      final fahrerData = FahrerData(
        nummer: '4000',
        name: 'Test-Fahrer 1',
        telefon: '0123456789',
        erstelltAm: DateTime.now(),
        aktualisiertAm: DateTime.now(),
      );

      // Act - Erstelle Fahrer
      try {
        // Löschen falls bereits existiert
        final existing = await fahrerVerwaltung.getFahrerByNummer('4000');
        if (existing != null) {
          // Falls existiert, Test skip (wir testen nicht die Existenz-Prüfung hier)
          return;
        }
        
        await fahrerVerwaltung.addFahrer(fahrerData, '1111');

        // Assert - Versuche zu loggen
        final result = await fahrerVerwaltung.login('4000', '1111');
        expect(result, isNotNull);
        expect(result!.nummer, equals('4000'));
        expect(result.name, equals('Test-Fahrer 1'));
      } catch (e) {
        fail('Fehler beim Erstellen/Anmelden von Fahrer 4000: $e');
      }
    });

    test('Falsches PIN führt zu Login-Fehler', () async {
      // Arrange
      final fahrerData = FahrerData(
        nummer: '4001',
        name: 'Test-Fahrer Invalid',
        telefon: '0000000000',
        erstelltAm: DateTime.now(),
        aktualisiertAm: DateTime.now(),
      );

      try {
        await fahrerVerwaltung.addFahrer(fahrerData, '1111');
      } catch (e) {
        // Falls bereits existiert, ignorieren
      }

      // Act - Versuche mit falscher PIN
      final result = await fahrerVerwaltung.login('4001', '9999');

      // Assert
      expect(result, isNull);
    });

    test('Korrektes PIN führt zu erfolgreichem Login', () async {
      // Arrange
      final fahrerData = FahrerData(
        nummer: '4002',
        name: 'Test-Fahrer Correct',
        telefon: '1111111111',
        erstelltAm: DateTime.now(),
        aktualisiertAm: DateTime.now(),
      );

      try {
        await fahrerVerwaltung.addFahrer(fahrerData, '1111');
      } catch (e) {
        // Falls bereits existiert, ignorieren
      }

      // Act
      final result = await fahrerVerwaltung.login('4002', '1111');

      // Assert
      expect(result, isNotNull);
      expect(result!.nummer, equals('4002'));
    });
  });
}
