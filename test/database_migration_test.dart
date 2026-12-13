import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/services/database_service.dart';
import 'package:getraenke_zustellung/services/fahrer_profil_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Datenbank-Migration v2→v3: Alte Tabelle wird korrekt migriert',
      () async {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
    final directory = await Directory.systemTemp.createTemp('migration-test-');
    final originalPath = await databaseFactoryFfi.getDatabasesPath();
    await databaseFactoryFfi.setDatabasesPath(directory.path);

    addTearDown(() async {
      await databaseFactoryFfi.setDatabasesPath(originalPath);
      await directory.delete(recursive: true);
    });

    // Schritt 1: Erstelle alte Datenbank mit v2 Schema (ohne Timestamps)
    print('✓ Erstelle alte Datenbank mit v2 Schema...');
    final dbPath = directory.path;
    var db = await sqflite.openDatabase(
      '$dbPath/getraenke_tour.db',
      version: 2,
      onCreate: (db, version) async {
        // Erstelle alte Tabelle wie in v2
        await db.execute('''
          CREATE TABLE fahrer_profil (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            nummer TEXT NOT NULL,
            name TEXT NOT NULL,
            telefon TEXT NOT NULL,
            salt TEXT NOT NULL,
            hash TEXT NOT NULL,
            fehlversuche INTEGER NOT NULL DEFAULT 0,
            gesperrt_bis TEXT
          )
        ''');
      },
    );

    // Schritt 2: Füge Testdaten in alte Tabelle ein
    print('✓ Füge Testdaten in alte Tabelle ein...');
    await db.insert('fahrer_profil', {
      'id': 1,
      'nummer': '4000',
      'name': 'TestFahrer',
      'telefon': '0123456789',
      'salt': 'TEST_SALT',
      'hash': 'TEST_HASH',
      'fehlversuche': 0,
      'gesperrt_bis': null,
    });
    await db.close();

    // Schritt 3: Öffne Datenbank mit neuem Schema (v3)
    print('✓ Öffne Datenbank mit v3 Schema (triggert Migration)...');
    db = await sqflite.openDatabase(
      '$dbPath/getraenke_tour.db',
      version: 3,
      onUpgrade: (db, oldVersion, newVersion) async {
        print('  → Migration: v$oldVersion → v$newVersion');
        if (oldVersion < 3) {
          // Simuliere Migration wie in DatabaseService
          try {
            final tables = await db.rawQuery(
              "SELECT name FROM sqlite_master WHERE type='table' AND name='fahrer_profil'"
            );
            
            if (tables.isNotEmpty) {
              try {
                await db.rawQuery("SELECT erstellt_am FROM fahrer_profil LIMIT 0");
                print('  → Spalten existieren bereits, keine Migration nötig');
              } catch (e) {
                print('  → Alte Spalten gefunden, migriere Tabelle...');
                await db.execute('''
                  CREATE TABLE fahrer_profil_backup AS 
                  SELECT id, nummer, name, telefon, salt, hash, fehlversuche, gesperrt_bis 
                  FROM fahrer_profil
                ''');
                await db.execute('DROP TABLE fahrer_profil');
                await db.execute('''
                  CREATE TABLE fahrer_profil (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    nummer TEXT NOT NULL UNIQUE,
                    name TEXT NOT NULL,
                    telefon TEXT NOT NULL,
                    salt TEXT NOT NULL,
                    hash TEXT NOT NULL,
                    fehlversuche INTEGER NOT NULL DEFAULT 0,
                    gesperrt_bis TEXT,
                    erstellt_am TEXT NOT NULL,
                    aktualisiert_am TEXT NOT NULL
                  )
                ''');
                await db.execute('''
                  INSERT INTO fahrer_profil 
                  (id, nummer, name, telefon, salt, hash, fehlversuche, gesperrt_bis, erstellt_am, aktualisiert_am)
                  SELECT id, nummer, name, telefon, salt, hash, fehlversuche, gesperrt_bis,
                    datetime('now'), datetime('now')
                  FROM fahrer_profil_backup
                ''');
                await db.execute('DROP TABLE fahrer_profil_backup');
                print('  → Migration erfolgreich abgeschlossen');
              }
            }
          } catch (e) {
            print('  → Fehler bei Migration: $e');
            rethrow;
          }
        }
      },
    );

    // Schritt 4: Verifiziere, dass Daten noch vorhanden sind
    print('✓ Verifiziere migierte Daten...');
    final rows = await db.query('fahrer_profil');
    expect(rows.length, 1);
    expect(rows[0]['nummer'], '4000');
    expect(rows[0]['name'], 'TestFahrer');
    print('  → Daten erfolgreich migriert: ${rows[0]['name']}');

    // Schritt 5: Verifiziere, dass neue Spalten existieren
    print('✓ Verifiziere neue Spalten...');
    final rowWithTimestamp = await db.query('fahrer_profil');
    expect(rowWithTimestamp[0]['erstellt_am'], isNotNull);
    expect(rowWithTimestamp[0]['aktualisiert_am'], isNotNull);
    print('  → Timestamps vorhanden:');
    print('    - erstellt_am: ${rowWithTimestamp[0]['erstellt_am']}');
    print('    - aktualisiert_am: ${rowWithTimestamp[0]['aktualisiert_am']}');

    // Schritt 6: Teste neuen Code mit migierter Tabelle
    print('✓ Teste neuen FahrerProfilService mit migierter Tabelle...');
    final service = FahrerProfilService();
    final geladen = await service.laden();
    expect(geladen, isNotNull);
    expect(geladen!.nummer, '4000');
    expect(geladen.name, 'TestFahrer');
    print('  → FahrerProfilService funktioniert mit migierter Tabelle');

    await db.close();
    print('\n✅ Migration v2→v3 erfolgreich getestet!');
  });
}
