import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/models/pfand_katalog.dart';
import 'package:getraenke_zustellung/providers/pfand_provider.dart';
import 'package:getraenke_zustellung/screens/pfand_admin_screen.dart';
import 'package:getraenke_zustellung/services/database_service.dart';
import 'package:getraenke_zustellung/services/pfand_import_service.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakePfandProvider extends PfandProvider {
  final List<PfandArtikel> entries = [const PfandArtikel('1', 'Kiste', 3.10)];
  @override
  bool get isLoading => false;
  @override
  String? get error => null;
  @override
  List<PfandArtikel> get artikel => entries;
  @override
  Future<bool> hasAdmin() async => true;
  @override
  Future<bool> verifyAdmin(String password) async => password == 'richtig';
  @override
  Future<void> save(PfandArtikel artikel, {bool neu = false}) async {
    if (neu) {
      entries.add(artikel);
    } else {
      entries[entries.indexWhere((item) => item.nummer == artikel.nummer)] =
          artikel;
    }
    notifyListeners();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Softdrink-Pfandkatalog prüft Format, Preise und eindeutige Nummern',
      () {
    final service = PfandImportService();
    final artikel = service.parse('''
      {"format":"softdrink2000_pfand_v1","artikel":[
        {"nummer":"310","bezeichnung":"Kiste","preis":3.10},
        {"nummer":"LEER","bezeichnung":"Leer","preis":0}
      ]}
    ''');
    expect(artikel.map((e) => e.nummer), ['310', 'LEER']);
    expect(artikel.first.pfand, 3.10);
    for (final json in [
      '{"format":"falsch","artikel":[]}',
      '{"format":"softdrink2000_pfand_v1","artikel":[]}',
      '{"format":"softdrink2000_pfand_v1","artikel":[{"nummer":"1","bezeichnung":"K","preis":1.234}]}',
      '{"format":"softdrink2000_pfand_v1","artikel":[{"nummer":"a","bezeichnung":"K","preis":1},{"nummer":"A","bezeichnung":"K","preis":1}]}',
    ]) {
      expect(() => service.parse(json), throwsFormatException);
    }
  });

  test('Migration, Pfandwerte und Admin-Zugang bleiben gespeichert', () async {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
    final directory = await Directory.systemTemp.createTemp('pfand-test-');
    final originalPath = await databaseFactoryFfi.getDatabasesPath();
    await databaseFactoryFfi.setDatabasesPath(directory.path);
    final databasePath = path.join(directory.path, 'getraenke_tour.db');
    final oldDb = await databaseFactoryFfi.openDatabase(databasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute(
                'CREATE TABLE aktive_tour (id INTEGER PRIMARY KEY, '
                'tour_id TEXT, fahrer_nummer TEXT, json_daten TEXT, aktualisiert_am TEXT)');
            await db.insert('aktive_tour', {'id': 1, 'tour_id': 'vorhanden'});
          },
        ));
    await oldDb.close();

    final provider = PfandProvider();
    await provider.load();
    expect(provider.error, isNull);
    expect(provider.artikel.any((item) => item.nummer == '9020'), isTrue);
    final db = await DatabaseService.instance.database;
    expect((await db.query('aktive_tour')).single['tour_id'], 'vorhanden');
    await provider.save(const PfandArtikel('9020', 'Neue Bezeichnung', 3.55));
    await provider.save(const PfandArtikel('TEST', 'Neuer Artikel', 2.45),
        neu: true);
    await provider.delete('TEST');
    final reloaded = PfandProvider();
    await reloaded.load();
    expect(reloaded.artikel.singleWhere((item) => item.nummer == '9020').pfand,
        3.55);
    expect(reloaded.artikel.any((item) => item.nummer == 'TEST'), isFalse);
    expect(await provider.hasAdmin(), isFalse);
    await expectLater(provider.createAdmin('kurz'), throwsStateError);
    expect(await provider.hasAdmin(), isFalse);
    await expectLater(
        provider.save(const PfandArtikel('TEST', 'Test', 1.234), neu: true),
        throwsStateError);
    await expectLater(
        provider.save(const PfandArtikel('TEST', 'Test', double.nan),
            neu: true),
        throwsStateError);
    await provider.createAdmin('sicheres-test-passwort');
    expect(await reloaded.hasAdmin(), isTrue);
    expect(await reloaded.verifyAdmin('falsch'), isFalse);
    expect(await reloaded.verifyAdmin('sicheres-test-passwort'), isTrue);
    final admin = (await db.query('pfand_admin')).single;
    expect(admin['hash'], isNot('sicheres-test-passwort'));
    await expectLater(
        provider.ersetzeKatalog([
          const PfandArtikel('310', 'Kiste', 3.10),
          const PfandArtikel('310', 'Doppelt', 3.10)
        ]),
        throwsStateError);
    expect(
        (await db.query('pfand_artikel',
                where: 'nummer = ?', whereArgs: ['9020']))
            .length,
        1);
    await provider.ersetzeKatalog([
      const PfandArtikel('310', 'Kiste Softdrink', 3.10),
      const PfandArtikel('240', 'Flaschenkiste', 2.40),
    ]);
    await reloaded.load();
    expect(reloaded.artikel.map((item) => item.nummer), ['240', '310']);
    expect(reloaded.artikel.last.pfand, 3.10);
    await db.close();
    await databaseFactoryFfi.setDatabasesPath(originalPath);
    await directory.delete(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Nur mit korrektem Passwort lässt sich Pfand bearbeiten',
      (tester) async {
    final provider = _FakePfandProvider();
    await tester.pumpWidget(ChangeNotifierProvider<PfandProvider>.value(
      value: provider,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => openPfandAdministration(context),
              child: const Text('Verwaltung'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Verwaltung'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'falsch');
    await tester.tap(find.text('Weiter'));
    await tester.pumpAndSettle();
    expect(find.text('Das Passwort ist falsch.'), findsOneWidget);
    expect(find.text('Pfandartikel verwalten'), findsNothing);
    await tester.enterText(find.byType(TextField), 'richtig');
    await tester.tap(find.text('Weiter'));
    await tester.pumpAndSettle();
    expect(find.text('Pfandartikel verwalten'), findsOneWidget);
    await tester.tap(find.text('Kiste'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'Kiste neu');
    await tester.enterText(find.byType(TextFormField).at(2), '3,55');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(provider.entries.single.bezeichnung, 'Kiste neu');
    expect(provider.entries.single.pfand, 3.55);
  });
}
