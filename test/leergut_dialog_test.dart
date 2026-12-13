import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/models/tour_models.dart';
import 'package:getraenke_zustellung/models/pfand_katalog.dart';
import 'package:getraenke_zustellung/screens/leergut_dialog.dart';

Auftrag _auftrag(BelegTyp typ) => Auftrag(
      auftragId: '1',
      belegTyp: typ,
      kunde: Kunde(kdNr: '1', name: 'Test', strasse: '', plz: '', ort: ''),
      zahlungsArtSoll: ZahlungsArt.bar,
      positionen: [],
      leergutRueckgabe: [
        LeergutPosition(
            gebindeId: 'LG-20-05',
            bezeichnung: 'Bierkiste alt',
            menge: 2,
            pfandEinzel: 3.10),
      ],
    );

Future<void> _open(WidgetTester tester, Auftrag auftrag) async {
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => showDialog(
            context: context,
            builder: (_) =>
                LeergutDialog(auftrag: auftrag, katalog: pfandKatalog),
          ),
          child: const Text('Öffnen'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Öffnen'));
  await tester.pumpAndSettle();
}

void main() {
  for (final typ in BelegTyp.values) {
    testWidgets('$typ: Rückpfand erst nach Übernahme durch den Fahrer',
        (tester) async {
      tester.view.physicalSize = const Size(384, 832);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auftrag = _auftrag(typ)
        ..leergutRueckgabe.clear()
        ..positionen.add(AuftragsPosition(
          pos: 1,
          artNr: 'A',
          bezeichnung: 'Kiste',
          mengeSoll: 2,
          einzelPreisBrutto: 10,
          pfandEinzel: 3.10,
        ));
      expect(auftrag.rueckPfandGesamt, 0);
      expect(auftrag.endSummeBrutto,
          closeTo(typ == BelegTyp.rechnung ? 26.20 : 0, 0.001));

      await _open(tester, auftrag);
      await tester.enterText(find.byType(TextField), '9020');
      await tester.pump();
      await tester.tap(find.byTooltip('9020 erhöhen'));
      await tester.pump();
      expect(auftrag.rueckPfandGesamt, 0);
      await tester.tap(find.text('In Auftrag übernehmen'));
      await tester.pumpAndSettle();

      final restored = Auftrag.fromJson(auftrag.toJson());
      expect(restored.leergutRueckgabe.single.menge, 1);
      expect(restored.rueckPfandGesamt, closeTo(3.10, 0.001));
      expect(restored.endSummeBrutto,
          closeTo(typ == BelegTyp.rechnung ? 23.10 : 0, 0.001));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Suchen und Rückgabe übernehmen erhält alte Positionen',
      (tester) async {
    tester.view.physicalSize = const Size(384, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auftrag = _auftrag(BelegTyp.rechnung);
    await _open(tester, auftrag);
    expect(tester.takeException(), isNull);
    expect(find.text('Kontrollzahl: 2 Stk.'), findsOneWidget);
    expect(find.text('Rückpfand: 6,20 €'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '9020');
    await tester.pump();
    expect(
        find.text('20 x 0,08 € + 1,50 € (Kasten Bier 0,5l)'), findsOneWidget);
    expect(find.textContaining('Flaschenkiste 10er'), findsNothing);
    await tester.tap(find.byTooltip('9020 erhöhen'));
    await tester.pump();
    expect(find.text('Rückpfand: 9,30 €'), findsOneWidget);
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '3');
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    expect(find.text('Kontrollzahl: 5 Stk.'), findsOneWidget);
    expect(find.text('Rückpfand: 15,50 €'), findsOneWidget);
    await tester.tap(find.byTooltip('9020 verringern'));
    await tester.pump();
    expect(find.text('Rückpfand: 12,40 €'), findsOneWidget);
    await tester.tap(find.byTooltip('9020 erhöhen'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'bierkiste alt');
    await tester.pump();
    expect(find.text('Bierkiste alt'), findsOneWidget);
    await tester.tap(find.text('In Auftrag übernehmen'));
    await tester.pumpAndSettle();

    expect(auftrag.leergutRueckgabe.map((p) => p.gebindeId),
        containsAll(['9020', 'LG-20-05']));
    expect(auftrag.rueckPfandGesamt, closeTo(15.5, 0.001));
    final restored = Auftrag.fromJson(auftrag.toJson());
    expect(restored.leergutRueckgabe.map((p) => p.gebindeId),
        containsAll(['9020', 'LG-20-05']));
    expect(restored.rueckPfandGesamt, closeTo(15.5, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Abbrechen verwirft Änderungen; Lieferschein ohne Pfandpreise',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auftrag = _auftrag(BelegTyp.lieferschein);
    await _open(tester, auftrag);
    expect(find.textContaining('Pfand:'), findsNothing);
    await tester.tap(find.byTooltip('9006 erhöhen'));
    await tester.pump();
    await tester.tap(find.byTooltip('Abbrechen'));
    await tester.pumpAndSettle();
    expect(auftrag.leergutRueckgabe.single.gebindeId, 'LG-20-05');
    expect(auftrag.leergutRueckgabe.single.menge, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Suche bleibt bei großer Schrift und Tastatur nutzbar',
      (tester) async {
    tester.view.physicalSize = const Size(384, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    final auftrag = _auftrag(BelegTyp.rechnung);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) =>
                  LeergutDialog(auftrag: auftrag, katalog: pfandKatalog),
            ),
            child: const Text('Öffnen'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Öffnen'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '9020');
    await tester.pumpAndSettle();
    expect(find.byTooltip('9020 erhöhen').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
