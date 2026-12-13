import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/models/tour_models.dart';

void main() {
  test('FoxPro-Zahlungsarten werden beim Import passend zugeordnet', () {
    final vorlage = Auftrag(
      auftragId: 'test',
      belegTyp: BelegTyp.rechnung,
      kunde: Kunde(kdNr: '1', name: 'Test', strasse: 'A', plz: '1', ort: 'B'),
      zahlungsArtSoll: ZahlungsArt.rechnung,
      positionen: [],
    ).toJson();
    for (final (source, expected) in [
      ('Überweisung', ZahlungsArt.rechnung),
      ('Bar', ZahlungsArt.bar),
      ('nur gegen Bar', ZahlungsArt.bar),
      (' Bankeinzug ', ZahlungsArt.lastschrift),
      ('Ecc-Karte', ZahlungsArt.ecKarte),
    ]) {
      final json = Map<String, dynamic>.from(vorlage)
        ..['zahlungsart_soll'] = source
        ..remove('zahlungsart_ist');
      final auftrag = Auftrag.fromJson(json);
      expect(auftrag.zahlungsArtSoll, expected, reason: source);
      expect(auftrag.zahlungsArtIst, expected, reason: source);
    }
  });

  test('Tour behält Mengen, Status und Belegdaten beim Speichern', () {
    final order = Auftrag(
      auftragId: '123',
      belegTyp: BelegTyp.rechnung,
      kunde: Kunde(kdNr: '42', name: 'Test', strasse: 'A', plz: '1', ort: 'B'),
      zahlungsArtSoll: ZahlungsArt.bar,
      zahlungsArtIst: ZahlungsArt.ecKarte,
      status: AuftragsStatus.erledigt,
      positionen: [
        AuftragsPosition(
          pos: 1,
          artNr: 'A',
          bezeichnung: 'Kiste',
          mengeSoll: 5,
          mengeIst: 3,
          einzelPreisBrutto: 10,
          pfandEinzel: 3.10,
        ),
      ],
      bruchUndZugaben: [
        BruchPosition(artNr: 'A', bezeichnung: 'Kiste', menge: 1, typ: 'BRUCH')
      ],
      fahrerNotiz: 'Hinweis',
      notizDauerhaftMerken: true,
      unterschriftBase64: 'test',
      fotoPfad: 'bild',
      abgeschlossenUm: DateTime.utc(2026, 12, 8),
    );
    final tour = Tour(
      tourId: 'test',
      datum: '2026-12-08',
      fahrerNummer: '1',
      fahrerName: 'Test',
      auftraege: [order],
    );
    final restored = Tour.fromJson(jsonDecode(jsonEncode(tour.toJson())));
    final actual = restored.auftraege.single;
    expect(actual.status, AuftragsStatus.erledigt);
    expect(actual.zahlungsArtIst, ZahlungsArt.ecKarte);
    expect(actual.positionen.single.mengeIst, 3);
    expect(actual.positionen.single.mengeSoll, 5);
    expect(actual.stornoMinusPositionen.single.mengeIst, -2);
    expect(actual.bruchUndZugaben.single.menge, 1);
    expect(actual.fahrerNotiz, 'Hinweis');
    expect(actual.notizDauerhaftMerken, isTrue);
    expect(actual.unterschriftBase64, 'test');
    expect(actual.fotoPfad, 'bild');
    expect(actual.abgeschlossenUm, DateTime.utc(2026, 12, 8));

    final legacy =
        jsonDecode(jsonEncode(order.toJson())) as Map<String, dynamic>;
    legacy.remove('positionen');
    final restoredLegacy = Auftrag.fromJson(legacy);
    expect(restoredLegacy.positionen, hasLength(1));
    expect(restoredLegacy.positionen.single.mengeIst, 3);
    expect(restoredLegacy.stornoMinusPositionen, hasLength(1));
  });
}
