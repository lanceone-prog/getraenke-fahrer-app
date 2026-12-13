import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/models/tour_models.dart';
import 'package:getraenke_zustellung/providers/tour_provider.dart';
import 'package:getraenke_zustellung/screens/abschluss_screen.dart';
import 'package:getraenke_zustellung/screens/auftrag_detail_screen.dart';
import 'package:provider/provider.dart';

Auftrag createAuftrag(BelegTyp typ) => Auftrag(
      auftragId: '1',
      belegTyp: typ,
      kunde: Kunde(
        kdNr: '11166',
        name: 'Alpha Getraenke',
        strasse: 'Bretonischer Ring 12',
        plz: '85630',
        ort: 'Grasbrunn',
        telefon: '12345',
        bemerkung: 'Hintereingang nutzen, Pfand steht links im Hof.',
      ),
      zahlungsArtSoll: ZahlungsArt.bar,
      positionen: [
        AuftragsPosition(
          pos: 1,
          artNr: '1',
          bezeichnung: 'Helles Vollbier 20x0,5l',
          mengeSoll: 8,
          einzelPreisBrutto: 16.90,
          pfandEinzel: 3.10,
        ),
        AuftragsPosition(
          pos: 2,
          artNr: '2',
          bezeichnung: 'Mineralwasser Classic 12x0,7l',
          mengeSoll: 5,
          einzelPreisBrutto: 6.50,
          pfandEinzel: 3.30,
        ),
      ],
      leergutRueckgabe: [
        LeergutPosition(
          gebindeId: '1',
          bezeichnung: 'Bierkiste',
          menge: 3,
          pfandEinzel: 3.10,
        ),
        LeergutPosition(
          gebindeId: '2',
          bezeichnung: 'Kiste',
          menge: 1,
          pfandEinzel: 3.42,
        ),
      ],
    );

void main() {
  testWidgets('Fahrer kann Rechnung auf Barzahlung ändern', (tester) async {
    tester.view.physicalSize = const Size(384, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auftrag = createAuftrag(BelegTyp.rechnung)
      ..zahlungsArtIst = ZahlungsArt.rechnung;
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TourProvider(),
        child: MaterialApp(home: AbschlussScreen(auftrag: auftrag)),
      ),
    );
    await tester.tap(find.text('BAR'));
    await tester.pumpAndSettle();
    expect(auftrag.zahlungsArtIst, ZahlungsArt.bar);
    expect(find.text('Kunde gibt (€)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(320, 640),
    const Size(384, 832),
    const Size(1024, 768),
  ]) {
    testWidgets('Summen und Aktionen passen bei $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final auftrag = createAuftrag(BelegTyp.rechnung);
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => TourProvider(),
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: AuftragDetailScreen(auftrag: auftrag),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(
        find.text('Waren + Pfand: 209.00 €  |  Rückpfand: -12.72 €'),
        findsOneWidget,
      );
      expect(find.text('Rundsumme: 196.28 €'), findsOneWidget);
      for (final label in [
        'Pfand / Leergut',
        'Bruch',
        'Nicht da',
        'Auftrag abschließen',
      ]) {
        expect(find.text(label), findsOneWidget);
        if (find.text(label).hitTestable().evaluate().isEmpty) {
          await tester.ensureVisible(find.text(label));
          await tester.pumpAndSettle();
        }
        expect(find.text(label).hitTestable(), findsOneWidget);
      }

      await tester.ensureVisible(find.text('Bruch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bruch'));
      await tester.pumpAndSettle();
      expect(find.text('Bruch / Zugabe erfassen'), findsOneWidget);
    });
  }

  testWidgets('Fahrer-Notiz bleibt bei geöffneter Tastatur erreichbar',
      (tester) async {
    tester.view.physicalSize = const Size(384, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    final auftrag = createAuftrag(BelegTyp.rechnung);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TourProvider(),
        child: MaterialApp(home: AuftragDetailScreen(auftrag: auftrag)),
      ),
    );
    await tester.ensureVisible(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hinweis');
    await tester.pump();
    expect(auftrag.fahrerNotiz, 'Hinweis');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mengenänderung aktualisiert die Summen', (tester) async {
    tester.view.physicalSize = const Size(384, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auftrag = createAuftrag(BelegTyp.rechnung);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TourProvider(),
        child: MaterialApp(home: AuftragDetailScreen(auftrag: auftrag)),
      ),
    );
    final minus = find.byIcon(Icons.remove).first;
    await tester.ensureVisible(minus);
    await tester.pumpAndSettle();
    await tester.tap(minus);
    await tester.pumpAndSettle();
    expect(auftrag.positionen.first.mengeIst, 7);
    expect(find.text('Rundsumme: 176.28 €'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lieferschein zeigt Aktionen ohne Rechnungsbeträge',
      (tester) async {
    tester.view.physicalSize = const Size(384, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auftrag = createAuftrag(BelegTyp.lieferschein);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TourProvider(),
        child: MaterialApp(
          home: AuftragDetailScreen(auftrag: auftrag),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Rundsumme:'), findsNothing);
    expect(find.text('Lieferpfand: 41.30 €  |  Rückpfand: 12.72 €'),
        findsOneWidget);
    expect(auftrag.endSummeBrutto, 0);
    expect(find.text('Auftrag abschließen').hitTestable(), findsOneWidget);
    await tester.ensureVisible(find.byIcon(Icons.remove).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.remove).first);
    await tester.pumpAndSettle();
    expect(find.text('Lieferpfand: 38.20 €  |  Rückpfand: 12.72 €'),
        findsOneWidget);
    expect(auftrag.endSummeBrutto, 0);
  });
}
