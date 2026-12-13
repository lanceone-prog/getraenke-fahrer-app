import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/models/tour_models.dart';
import 'package:getraenke_zustellung/models/pfand_katalog.dart';
import 'package:getraenke_zustellung/providers/tour_provider.dart';
import 'package:getraenke_zustellung/services/database_service.dart';
import 'package:getraenke_zustellung/services/fahrer_profil_service.dart';
import 'package:getraenke_zustellung/services/sync_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeSyncService extends SyncService {
  Tour? tour;
  int imports = 0;
  bool exportAbgebrochen = false;

  @override
  Future<Tour?> importTourFromFile() async {
    imports++;
    return tour;
  }

  @override
  Future<void> exportDayClosing(Tour tour) async {
    if (exportAbgebrochen) throw StateError('Teilen abgebrochen');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Fahrerprofil schützt gespeicherte Tour und begrenzt PIN-Versuche',
      () async {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
    final directory = await Directory.systemTemp.createTemp('fahrer-test-');
    final originalPath = await databaseFactoryFfi.getDatabasesPath();
    await databaseFactoryFfi.setDatabasesPath(directory.path);
    final db = await DatabaseService.instance.database;
    addTearDown(() async {
      await db.close();
      await databaseFactoryFfi.setDatabasesPath(originalPath);
      await directory.delete(recursive: true);
    });

    final service = FahrerProfilService();
    const profil = FahrerProfil(nummer: '4000', name: 'Test', telefon: '123');
    await expectLater(service.speichern(profil, '123'), throwsStateError);
    await service.speichern(profil, '1234');
    expect((await service.laden())!.nummer, '4000');
    expect((await db.query('fahrer_profil')).single['hash'], isNot('1234'));

    final tour = Tour(
      tourId: 'test',
      datum: '2026-10-09',
      fahrerNummer: '4000',
      fahrerName: 'Test',
      auftraege: [],
    );
    await DatabaseService.instance.saveTour(tour);
    await expectLater(
      service.speichern(
          const FahrerProfil(nummer: '4001', name: 'Andere', telefon: ''),
          '1234'),
      throwsStateError,
    );
    final provider = TourProvider();
    await provider.initFromLocalDb();
    expect(provider.aktuelleTour, isNull);
    expect(await provider.loginAndLoadTour('4001', '1234'), isFalse);
    expect(provider.aktuelleTour, isNull);
    expect(await provider.loginAndLoadTour('4000', '0000'), isFalse);
    expect(await provider.loginAndLoadTour('4000', '1234'), isTrue);
    expect(provider.aktuelleTour!.fahrerNummer, '4000');

    for (var i = 0; i < 5; i++) {
      expect(await service.pruefen('4000', '0000'), isFalse);
    }
    await expectLater(service.pruefen('4000', '1234'), throwsStateError);
    await service.speichern(profil, '5678');
    expect(await service.pruefen('4000', '5678'), isTrue);
    provider.dispose();

    await DatabaseService.instance.clearTour();
    final sync = _FakeSyncService()
      ..tour = Tour(
        tourId: 'other',
        datum: '2026-10-09',
        fahrerNummer: '4001',
        fahrerName: 'Test',
        auftraege: [],
      );
    final importer = TourProvider(syncService: sync);
    await importer.initFromLocalDb();
    expect(await importer.importFromFile('4000', '0000'), isFalse);
    expect(sync.imports, 0);
    expect(await importer.importFromFile('4000', '5678'), isFalse);
    expect(importer.errorMessage, contains('anderen Fahrer'));
    expect(await DatabaseService.instance.loadActiveTour(), isNull);
    sync.tour = tour;
    expect(await importer.importFromFile('4000', '5678'), isTrue);
    expect(importer.aktuelleTour!.fahrerNummer, '4000');
    expect((await DatabaseService.instance.loadActiveTour())!.tourId, 'test');
    importer.dispose();

    await DatabaseService.instance.clearTour();
    sync.tour = Tour(
      tourId: 'softdrink',
      datum: '2026-10-09',
      fahrerNummer: '4000',
      fahrerName: 'Test',
      auftraege: [],
      softdrinkPfandkatalog: [PfandArtikel('310', 'Kiste', 3.10)],
    );
    final softdrinkProvider = TourProvider(syncService: sync);
    await softdrinkProvider.initFromLocalDb();
    expect(await softdrinkProvider.importFromFile('4000', '5678'), isTrue);
    sync.exportAbgebrochen = true;
    await expectLater(softdrinkProvider.finishDayAndExport(), throwsStateError);
    expect(
        (await DatabaseService.instance.loadActiveTour())!.tourId, 'softdrink');
    sync.exportAbgebrochen = false;
    await softdrinkProvider.finishDayAndExport();
    expect(softdrinkProvider.aktuelleTour, isNotNull);
    expect(
        (await DatabaseService.instance.loadActiveTour())!.tourId, 'softdrink');
    await softdrinkProvider.closeExportedSoftdrinkTour();
    expect(await DatabaseService.instance.loadActiveTour(), isNull);
    softdrinkProvider.dispose();
  }, timeout: const Timeout(Duration(minutes: 2)));
}
