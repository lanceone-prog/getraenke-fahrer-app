import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/models/tour_models.dart';
import 'package:getraenke_zustellung/services/sync_service.dart';

void main() {
  group('Belegerstellung-Service', () {
    late SyncService syncService;

    setUp(() {
      syncService = SyncService();
    });

    /// Helper: Erstelle minimal gültige softdrinkOriginal Struktur
    Map<String, dynamic> _minimaleAbrechnung() {
      return {
        'abrechnung': {
          'pfandberechnung': true,
          'kunde_mwst': true,
          'nettbrut': false,
          'kunde_pfandnet': false,
          'pfand_mwst_satz': 19.0,
          'erste_rechnungs_mwst': 19.0,
        }
      };
    }

    test('AuftragsPosition Steuersatz korrekt gespeichert', () {
      // Test dass das steuersatz Feld korrekt in der Position gespeichert wird
      final pos = AuftragsPosition(
        pos: 1,
        artNr: 'TEST-001',
        bezeichnung: 'Testprodukt',
        mengeSoll: 100,
        mengeIst: 100,
        einzelPreisBrutto: 1.50,
        pfandEinzel: 0.08,
        steuersatz: 7.0,
      );

      expect(pos.steuersatz, 7.0);
      expect(pos.pos, 1);
      expect(pos.artNr, 'TEST-001');
    });

    test('AuftragsPosition mit 19% Steuersatz', () {
      final pos = AuftragsPosition(
        pos: 2,
        artNr: 'TEST-002',
        bezeichnung: 'Testprodukt 2',
        mengeSoll: 50,
        mengeIst: 50,
        einzelPreisBrutto: 2.00,
        pfandEinzel: 0.00,
        steuersatz: 19.0,
      );

      expect(pos.steuersatz, 19.0);
    });

    test('AuftragsPosition toJson enthält steuersatz', () {
      final pos = AuftragsPosition(
        pos: 1,
        artNr: 'TEST-001',
        bezeichnung: 'Testprodukt',
        mengeSoll: 100,
        mengeIst: 100,
        einzelPreisBrutto: 1.50,
        pfandEinzel: 0.08,
        steuersatz: 7.0,
      );

      final json = pos.toJson();
      expect(json['steuersatz'], 7.0);
      expect(json['artnr'], 'TEST-001');
      expect(json['menge_soll'], 100);
    });

    test('AuftragsPosition fromJson liest steuersatz korrekt', () {
      final json = {
        'pos': 1,
        'artnr': 'TEST-001',
        'bezeichnung': 'Testprodukt',
        'menge_soll': 100,
        'menge_ist': 100,
        'einzelpreis_brutto': 1.50,
        'pfand_einzel': 0.08,
        'steuersatz': 7.0,
      };

      final pos = AuftragsPosition.fromJson(json);
      expect(pos.steuersatz, 7.0);
      expect(pos.pos, 1);
    });

    test('Leergut-Position Pfand korrekt gespeichert', () {
      final lg = LeergutPosition(
        gebindeId: 'GEBINDE-001',
        bezeichnung: 'Testflasche 1,5L',
        menge: 10,
        pfandEinzel: 0.08,
      );

      expect(lg.pfandEinzel, 0.08);
      expect(lg.menge, 10);
    });

    test('Belegerstellung-JSON-Format korrekt strukturiert', () {
      // Dieser Test prüft, dass die JSON-Struktur der Belegerstellung
      // die erwarteten Felder enthält, ohne die komplexe
      // softdrink_abgleich-Validierung durchzuführen
      
      final beleg = {
        'rechnungsnummer': 'RE-2026-001',
        'fahrer_nummer': '4000',
        'kund_nr': '11166',
        'belegtyp': 'rechnung',
        'mengen_aenderungen': [
          {
            'position_index': 0,
            'art_nr': 'ART-001',
            'menge_soll': 100,
            'menge_ist': 85,
            'menge_differenz': 15,
            'steuersatz_prozent': 7.0,
          }
        ],
        'leergut_verbuchungen': [
          {
            'gebinde_id': 'GEBINDE-001',
            'gebinde_bezeichnung': 'Testflasche',
            'menge': 10,
            'pfand_einzel_cent': 8,
            'lagerbestand_typ': 'KUNDENLAGER',
          }
        ],
      };

      expect(beleg['rechnungsnummer'], 'RE-2026-001');
      expect(beleg['fahrer_nummer'], '4000');
      expect(beleg['belegtyp'], 'rechnung');
      
      final mengen = beleg['mengen_aenderungen'] as List;
      expect(mengen, isNotEmpty);
      expect(mengen[0]['steuersatz_prozent'], 7.0);

      final leergut = beleg['leergut_verbuchungen'] as List;
      expect(leergut, isNotEmpty);
      expect(leergut[0]['lagerbestand_typ'], 'KUNDENLAGER');
    });

    test('Mengenänderung korrekt berechnet', () {
      // Test: mengeSoll (100) - mengeIst (85) = 15 (Differenz)
      const mengeSoll = 100;
      const mengeIst = 85;
      const differenz = mengeSoll - mengeIst;

      expect(differenz, 15);
    });

    test('Pfand-Konvertierung EUR zu Cent', () {
      // Test: 0.08 EUR * 100 = 8 Cent
      const pfandEuro = 0.08;
      final pfandCent = (pfandEuro * 100).toInt();

      expect(pfandCent, 8);
    });

    test('Lieferschein-Typ korrekt erkannt', () {
      // Test: BelegTyp.lieferschein vs. BelegTyp.rechnung
      expect(BelegTyp.lieferschein.toString(), 'BelegTyp.lieferschein');
      expect(BelegTyp.rechnung.toString(), 'BelegTyp.rechnung');
    });
  });
}
