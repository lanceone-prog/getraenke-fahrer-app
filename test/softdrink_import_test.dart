import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:getraenke_zustellung/services/sync_service.dart';
import 'package:getraenke_zustellung/services/softdrink_abgleich.dart';
import 'package:getraenke_zustellung/models/tour_models.dart';
import 'package:getraenke_zustellung/providers/tour_provider.dart';
import 'package:getraenke_zustellung/screens/abschluss_screen.dart';
import 'package:getraenke_zustellung/screens/auftrag_detail_screen.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> auftrag({
  double netto = 3.67,
  double pfand = 2.40,
  double rueckpfand = 0,
  double original = 7.22,
  bool bruttoPfand = false,
}) =>
    <String, dynamic>{
      'auftrag_id': '1',
      're_nr': 1,
      'abrechnung': {
        'original_brutto': original,
        'nettbrut': bruttoPfand,
        'pfandberechnung': true,
        'kunde_mwst': true,
        'kunde_pfandnet': bruttoPfand,
        'pfand_mwst_satz': 19,
        'pfand_rueckgabe_original': rueckpfand,
      },
      'positionen': [
        <String, dynamic>{
          'menge_soll': 1,
          'gesamtpreis_netto': netto,
          'lieferpfand_gesamt': pfand,
          'mwst_satz': 19,
        }
      ],
      'leergut_vorhanden': [
        if (rueckpfand > 0) {'menge': 1, 'betrag_gesamt': rueckpfand}
      ],
    };

void main() {
  Map<String, dynamic> tourV2() {
    final order = auftrag(original: 14.45);
    order.addAll({
      'beleg_typ': 'RECHNUNG',
      'zahlungsart_soll': 'BAR',
      'kunde': {
        'kdnr': '1',
        'name': 'Test',
        'strasse': 'Teststrasse 1',
        'plz': '12345',
        'ort': 'Testort',
        'telefon': '',
        'bemerkung': ''
      },
    });
    final pos = (order['positionen'] as List).single as Map<String, dynamic>;
    pos.addAll({
      'pos': 1,
      'artnr': 'A',
      'bezeichnung': 'Testgetränk',
      'menge_soll': 2,
      'einzelpreis_netto': 3.67,
      'rabatt_prozent': 0,
      'gesamtpreis_netto': 7.34,
      'waren_mwst_gesamt': 1.3946,
      'waren_brutto_gesamt': 8.7346,
      'lieferpfand_gesamt': 4.8,
      'einzelpreis_brutto': 4.3673,
      'pfand_einzel': 2.4,
      'biersteuer': 0,
    });
    return {
      'format': 'softdrink2000_v2',
      'tour_id': 'test',
      'datum': '2026-10-09',
      'fahrer_name': 'Test',
      'mitarbeiter_nr': '4000',
      'pfand_artikel': [
        {'nummer': '310', 'bezeichnung': 'Kiste', 'preis': 3.10}
      ],
      'auftraege': [order],
    };
  }

  test(
      'V2-Tour behält geprüfte Beträge und Pfandkatalog bei Änderungen und Neustart',
      () {
    final tour = SyncService().parseTourForImport(jsonEncode(tourV2()));
    final order = tour.auftraege.single;
    expect(order.endSummeBrutto, 14.45);
    order.positionen.single.mengeIst = 1;
    order.leergutRueckgabe.add(LeergutPosition(
        gebindeId: '310', bezeichnung: 'Kiste', menge: 1, pfandEinzel: 3.10));
    expect(order.endSummeBrutto, 3.53);
    order.status = AuftragsStatus.erledigt;
    expect(tour.tagesKasseBar, 0);
    final restored = Tour.fromJson(jsonDecode(jsonEncode(tour.toJson())));
    expect(restored.auftraege.single.endSummeBrutto, 3.53);
    expect(restored.softdrinkPfandkatalog!.single.nummer, '310');
    expect(restored.auftraege.single.softdrinkOriginal!['re_nr'], 1);
  });

  test('V2-Import lehnt veränderte Aufträge und unvollständigen Katalog ab',
      () {
    final modified = tourV2();
    ((modified['auftraege'] as List).single as Map<String, dynamic>)['status'] =
        'ERLEDIGT';
    expect(() => SyncService().parseTourForImport(jsonEncode(modified)),
        throwsFormatException);
    final noCatalog = tourV2()..['pfand_artikel'] = [];
    expect(() => SyncService().parseTourForImport(jsonEncode(noCatalog)),
        throwsFormatException);
    final delivery = tourV2();
    ((delivery['auftraege'] as List).single
        as Map<String, dynamic>)['beleg_typ'] = 'LIEFERSCHEIN';
    expect(() => SyncService().parseTourForImport(jsonEncode(delivery)),
        throwsFormatException);
  });

  test(
      'Rückmeldung trennt Kontrollbetrag und neue Rückgabe und ist kein Import',
      () {
    final service = SyncService();
    final tour = service.parseTourForImport(jsonEncode(tourV2()));
    final order = tour.auftraege.single;
    order.positionen.single.mengeIst = 1;
    order.leergutRueckgabe.add(LeergutPosition(
        gebindeId: '310', bezeichnung: 'Kiste', menge: 1, pfandEinzel: 3.10));
    final export = service.erstelleSoftdrinkRueckmeldung(tour);
    final exportedOrder = (export['auftraege'] as List).single as Map;
    expect(export['format'], 'softdrink2000_rueckmeldung_v1');
    expect(export.containsKey('tageskasse_bar_soll'), isFalse);
    expect(exportedOrder['kontrollbetrag'], 3.53);
    expect(exportedOrder.containsKey('endsumme_brutto'), isFalse);
    expect(exportedOrder.containsKey('positionen_final'), isFalse);
    expect(exportedOrder.containsKey('zahlungsart_ist'), isFalse);
    expect(() => service.parseTourForImport(jsonEncode(export)),
        throwsFormatException);
    final bericht = service.erstelleSoftdrinkVorschau(tour);
    expect(bericht, contains('KEINE RECHNUNG UND KEINE VERBUCHUNG'));
    expect(bericht, contains('bestellt 2, Ist-Menge 1'));
    expect(bericht, contains('Neue Rückgaben'));
    expect(bericht, contains('310 Kiste: 1 x 3.10 EUR'));
    expect(bericht, contains('Kontrollbetrag: 3.53 EUR'));
  });

  test('Bericht zeigt bereits gebuchte und neue Rückgaben getrennt', () {
    final input = tourV2();
    final order = (input['auftraege'] as List).single as Map<String, dynamic>;
    final abrechnung = order['abrechnung'] as Map<String, dynamic>;
    abrechnung['pfand_rueckgabe_original'] = 3.10;
    abrechnung['original_brutto'] = 10.76;
    order['leergut_vorhanden'] = [
      {
        'gebinde_id': '310',
        'bezeichnung': 'Kiste',
        'menge': 1,
        'betrag_gesamt': 3.10
      }
    ];
    final service = SyncService();
    final tour = service.parseTourForImport(jsonEncode(input));
    tour.auftraege.single.leergutRueckgabe.add(LeergutPosition(
        gebindeId: '310', bezeichnung: 'Kiste', menge: 1, pfandEinzel: 3.10));
    final bericht = service.erstelleSoftdrinkVorschau(tour);
    expect(bericht, contains('310 Kiste: 1, Ausgangswert 3.1 EUR'));
    expect(bericht, contains('310 Kiste: 1 x 3.10 EUR'));
    expect(bericht, contains('Kontrollbetrag: 7.07 EUR'));
  });

  testWidgets('Softdrink-Fahreransichten zeigen Kontrolle statt Kassierung',
      (tester) async {
    final tour = SyncService().parseTourForImport(jsonEncode(tourV2()));
    final order = tour.auftraege.single;
    order.leergutRueckgabe.add(LeergutPosition(
        gebindeId: '310', bezeichnung: 'Kiste', menge: 1, pfandEinzel: 3.10));
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => TourProvider(),
      child: MaterialApp(home: AuftragDetailScreen(auftrag: order)),
    ));
    expect(find.textContaining('Kontrollbetrag'), findsOneWidget);
    expect(find.textContaining('Katalogwert vor Steuer'), findsOneWidget);
    expect(find.textContaining('dauerhaft für diesen Kunden'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => TourProvider(),
      child: MaterialApp(home: AbschlussScreen(auftrag: order)),
    ));
    expect(find.textContaining('Keine Zahlungsaufforderung'), findsOneWidget);
    expect(find.text('BAR'), findsNothing);
    expect(find.text('Kunde gibt (€)'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('Ungültige Dezimalkommas werden ausdrücklich zurückgewiesen', () {
    expect(
      () => SyncService().parseTourForImport(
          '{"mitarbeiter_nr":"4000","auftraege":[{"preis":3,67}]}'),
      throwsA(isA<FormatException>()
          .having((e) => e.message, 'message', contains('Dezimalpunkt'))),
    );
  });

  test('Softdrink-Belege ohne bestätigtes Steuerformat werden abgelehnt', () {
    final content = jsonEncode({
      'mitarbeiter_nr': '4000',
      'auftraege': [
        {'auftrag_id': '1', 're_nr': 1, 'positionen': []}
      ],
    });
    expect(
      () => SyncService().parseTourForImport(content),
      throwsA(isA<FormatException>()
          .having((e) => e.message, 'message', contains('nicht sicher'))),
    );
  });

  test(
      'Originalabgleich berücksichtigt Rabatt, vorhandenes Leergut und Pfandmodus',
      () {
    for (final order in [
      auftrag(),
      auftrag(netto: 12.138, pfand: 3.10, rueckpfand: 6.60, original: 10.28),
      auftrag(rueckpfand: 3.10, original: 3.53),
      auftrag(netto: 3.6639, original: 6.76, bruttoPfand: true),
    ]) {
      expect(() => SoftdrinkAbgleich.pruefeOriginal(order), returnsNormally);
    }
  });

  test('Abweichungen und unklare Steuermodi werden zurückgewiesen', () {
    final falsch = auftrag(original: 7.23);
    expect(
        () => SoftdrinkAbgleich.pruefeOriginal(falsch),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', contains('Originalbetrag'))));
    final unklar = auftrag();
    (unklar['abrechnung'] as Map<String, dynamic>)['kunde_pfandnet'] = true;
    expect(
        () => SoftdrinkAbgleich.pruefeOriginal(unklar), throwsFormatException);
    final leergut = auftrag(rueckpfand: 3.10, original: 3.53);
    (leergut['leergut_vorhanden'] as List).clear();
    expect(
        () => SoftdrinkAbgleich.pruefeOriginal(leergut), throwsFormatException);
  });

  test('Auch mit bestandenem Originalabgleich bleibt der Import gesperrt', () {
    final content = jsonEncode({
      'format': 'softdrink2000_v1',
      'mitarbeiter_nr': '4000',
      'auftraege': [auftrag()],
    });
    expect(
        () => SyncService().parseTourForImport(content),
        throwsA(isA<FormatException>().having(
            (e) => e.message, 'message', contains('noch nicht freigegeben'))));
  });

  test('Kontrollbetrag rechnet Menge und neue Rückgabe getrennt vom Altpfand',
      () {
    final order = auftrag(original: 14.45);
    final pos = (order['positionen'] as List).single as Map<String, dynamic>;
    pos.addAll({
      'menge_soll': 2,
      'einzelpreis_netto': 3.67,
      'rabatt_prozent': 0,
      'gesamtpreis_netto': 7.34,
      'waren_mwst_gesamt': 1.3946,
      'waren_brutto_gesamt': 8.7346,
      'lieferpfand_gesamt': 4.80,
      'biersteuer': 0,
    });
    int rechnen(int menge, int rueckgabe) =>
        SoftdrinkAbgleich.kontrollbetragCent(order, gelieferteMengen: [
          menge
        ], neueRueckgaben: [
          if (rueckgabe > 0)
            SoftdrinkRueckgabe(menge: rueckgabe, einzelpreisCent: 310),
        ]);
    expect(rechnen(2, 0), 1445);
    expect(rechnen(1, 1), 353);
    expect(rechnen(1, 2), -15);
    expect(rechnen(0, 0), 0);
    expect(() => rechnen(3, 0), throwsFormatException);
  });

  test('Rabatt und Bruttopfand verwenden Positionswerte und vier Stellen', () {
    final rabatt =
        auftrag(netto: 12.138, pfand: 3.10, rueckpfand: 6.60, original: 10.28);
    final rabattPos =
        (rabatt['positionen'] as List).single as Map<String, dynamic>;
    rabattPos.addAll({
      'einzelpreis_netto': 14.28,
      'rabatt_prozent': 15,
      'waren_mwst_gesamt': 2.3062,
      'waren_brutto_gesamt': 14.4442,
      'biersteuer': 0,
    });
    expect(
        SoftdrinkAbgleich.kontrollbetragCent(rabatt,
            gelieferteMengen: [1], neueRueckgaben: []),
        1028);
    expect(
        SoftdrinkAbgleich.kontrollbetragCent(rabatt, gelieferteMengen: [
          1
        ], neueRueckgaben: [
          const SoftdrinkRueckgabe(menge: 1, einzelpreisCent: 310)
        ]),
        659);

    final brutto = auftrag(netto: 3.6639, original: 6.76, bruttoPfand: true);
    final bruttoPos =
        (brutto['positionen'] as List).single as Map<String, dynamic>;
    bruttoPos.addAll({
      'einzelpreis_netto': 3.6639,
      'rabatt_prozent': 0,
      'waren_mwst_gesamt': 0.6961,
      'waren_brutto_gesamt': 4.36,
      'biersteuer': 0,
    });
    expect(
        SoftdrinkAbgleich.kontrollbetragCent(brutto, gelieferteMengen: [
          1
        ], neueRueckgaben: [
          const SoftdrinkRueckgabe(menge: 1, einzelpreisCent: 310)
        ]),
        366);
  });

  test('Fehlende Details und nicht eindeutig teilbares Pfand werden abgelehnt',
      () {
    final unvollstaendig = auftrag();
    expect(
        () => SoftdrinkAbgleich.kontrollbetragCent(unvollstaendig,
            gelieferteMengen: [1], neueRueckgaben: []),
        throwsFormatException);
    final order = auftrag(original: 14.45);
    final pos = (order['positionen'] as List).single as Map<String, dynamic>;
    pos.addAll({
      'menge_soll': 2,
      'einzelpreis_netto': 3.67,
      'rabatt_prozent': 0,
      'gesamtpreis_netto': 7.34,
      'waren_mwst_gesamt': 1.3946,
      'waren_brutto_gesamt': 8.7346,
      'lieferpfand_gesamt': 4.8001,
      'biersteuer': 0,
    });
    expect(
        () => SoftdrinkAbgleich.kontrollbetragCent(order,
            gelieferteMengen: [1], neueRueckgaben: []),
        throwsFormatException);
  });

  test('Gemischte Steuersätze mit eindeutigem Pfandsatz je Position rechnen',
      () {
    final order = auftrag(original: 9.36);
    final abrechnung = order['abrechnung'] as Map<String, dynamic>;
    abrechnung['erste_rechnungs_mwst'] = 19;
    final positionen = order['positionen'] as List;
    (positionen.first as Map<String, dynamic>).addAll({
      'einzelpreis_netto': 3.67,
      'rabatt_prozent': 0,
      'waren_mwst_gesamt': 0.6973,
      'waren_brutto_gesamt': 4.3673,
      'biersteuer': 0,
    });
    positionen.add(<String, dynamic>{
      'menge_soll': 1,
      'einzelpreis_netto': 2,
      'rabatt_prozent': 0,
      'gesamtpreis_netto': 2,
      'mwst_satz': 7,
      'waren_mwst_gesamt': 0.14,
      'waren_brutto_gesamt': 2.14,
      'lieferpfand_gesamt': 0,
      'biersteuer': 0,
    });
    expect(
        SoftdrinkAbgleich.kontrollbetragCent(order,
            gelieferteMengen: [1, 1], neueRueckgaben: []),
        936);
    expect(
        SoftdrinkAbgleich.kontrollbetragCent(order, gelieferteMengen: [
          1,
          0
        ], neueRueckgaben: [
          const SoftdrinkRueckgabe(menge: 1, einzelpreisCent: 310)
        ]),
        353);
    abrechnung['erste_rechnungs_mwst'] = 7;
    expect(
        () => SoftdrinkAbgleich.kontrollbetragCent(order,
            gelieferteMengen: [1, 1], neueRueckgaben: []),
        throwsFormatException);
    abrechnung.remove('erste_rechnungs_mwst');
    expect(
        () => SoftdrinkAbgleich.kontrollbetragCent(order,
            gelieferteMengen: [1, 1], neueRueckgaben: []),
        throwsFormatException);
  });
}
