import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/models/tour_models.dart';
import 'package:getraenke_zustellung/providers/tour_provider.dart';
import 'package:getraenke_zustellung/screens/dashboard_screen.dart';
import 'package:getraenke_zustellung/screens/tour_liste_screen.dart';
import 'package:getraenke_zustellung/services/maps_service.dart';
import 'package:provider/provider.dart';

Auftrag _auftrag(int index, {AuftragsStatus status = AuftragsStatus.offen}) =>
    Auftrag(
      auftragId: '$index',
      belegTyp: BelegTyp.rechnung,
      kunde: Kunde(
        kdNr: '$index',
        name: 'Kunde $index',
        strasse: 'Straße & Platz $index',
        plz: '12345',
        ort: 'München',
      ),
      zahlungsArtSoll: ZahlungsArt.bar,
      positionen: [],
      status: status,
    );

class _Provider extends TourProvider {
  final List<Auftrag> orders;
  _Provider(this.orders);

  @override
  Tour get aktuelleTour => Tour(
        tourId: 'test',
        datum: '2026-12-08',
        fahrerNummer: '999',
        fahrerName: 'Test',
        abfahrtCheckOk: true,
        auftraege: orders,
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const urlChannel = MethodChannel('plugins.flutter.io/url_launcher');
  const whatsappChannel = MethodChannel('getraenke_zustellung/whatsapp');

  testWidgets('Maps übergibt offene Stopps sortiert und korrekt kodiert',
      (tester) async {
    Uri? opened;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(urlChannel,
        (call) async {
      expect(call.method, 'launch');
      opened = Uri.parse((call.arguments as Map)['url'] as String);
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(urlChannel, null));
    final orders = [
      _auftrag(1, status: AuftragsStatus.erledigt),
      _auftrag(2),
      _auftrag(3, status: AuftragsStatus.nichtAngetroffen),
      _auftrag(4),
    ];
    expect(await MapsService.startSortedRoute(orders), MapsResult.gestartet);
    expect(opened!.host, 'www.google.com');
    expect(opened!.path, '/maps/dir/');
    expect(opened!.queryParameters['api'], '1');
    expect(opened!.queryParameters['destination'],
        orders[3].kunde.vollstaendigeAdresse);
    expect(opened!.queryParameters['waypoints'],
        '${orders[1].kunde.vollstaendigeAdresse}|${orders[2].kunde.vollstaendigeAdresse}');
    expect(opened!.queryParameters['travelmode'], 'driving');

    expect(await MapsService.navigateToCustomer(orders.first.kunde),
        MapsResult.gestartet);
    expect(opened!.queryParameters['destination'],
        orders.first.kunde.vollstaendigeAdresse);
    expect(opened!.queryParameters.containsKey('waypoints'), isFalse);
  });

  testWidgets('Maps übergibt mehr als 15 Stopps und meldet Fehler',
      (tester) async {
    var launchResult = true;
    var calls = 0;
    Uri? opened;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(urlChannel,
        (call) async {
      calls++;
      opened = Uri.parse((call.arguments as Map)['url'] as String);
      return launchResult;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(urlChannel, null));
    expect(await MapsService.startSortedRoute([]), MapsResult.keineStopps);
    expect(calls, 0);
    final orders = List.generate(16, _auftrag);
    expect(await MapsService.startSortedRoute(orders), MapsResult.gestartet);
    expect(opened!.pathSegments, [
      'maps',
      'dir',
      '',
      ...orders.map((order) => order.kunde.vollstaendigeAdresse),
    ]);
    launchResult = false;
    expect(await MapsService.startSortedRoute([_auftrag(1)]),
        MapsResult.fehlgeschlagen);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(urlChannel,
        (call) async => throw PlatformException(code: 'launch_failed'));
    expect(await MapsService.navigateToCustomer(_auftrag(1).kunde),
        MapsResult.fehlgeschlagen);
  });

  testWidgets('Bei langen Routen muss die Warnung bestätigt werden',
      (tester) async {
    var calls = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(urlChannel,
        (call) async {
      calls++;
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(urlChannel, null));
    await tester.pumpWidget(ChangeNotifierProvider<TourProvider>(
      create: (_) => _Provider(List.generate(16, _auftrag)),
      child: const MaterialApp(home: TourListeScreen()),
    ));
    await tester.tap(find.text('An Google Maps übergeben'));
    await tester.pumpAndSettle();
    expect(find.textContaining('16 Stopps'), findsOneWidget);
    expect(calls, 0);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(calls, 0);
    await tester.tap(find.text('An Google Maps übergeben'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trotzdem öffnen'));
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('Tourliste zeigt einen fehlgeschlagenen Maps-Start an',
      (tester) async {
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(urlChannel, (call) async => false);
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(urlChannel, null));
    await tester.pumpWidget(ChangeNotifierProvider<TourProvider>(
      create: (_) => _Provider([_auftrag(1)]),
      child: const MaterialApp(home: TourListeScreen()),
    ));
    await tester.tap(find.text('An Google Maps übergeben'));
    await tester.pump();
    expect(find.textContaining('Google Maps konnte nicht geöffnet werden'),
        findsOneWidget);
  });

  testWidgets('WhatsApp öffnet die App und meldet fehlende Installation',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view.physicalSize = const Size(384, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var available = true;
    var calls = 0;
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(whatsappChannel, (call) async {
      expect(call.method, 'open');
      calls++;
      return available;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(whatsappChannel, null));
    await tester.pumpWidget(ChangeNotifierProvider<TourProvider>(
      create: (_) => _Provider([]),
      child: const MaterialApp(home: DashboardScreen()),
    ));
    await tester.ensureVisible(find.text('WhatsApp'));
    await tester.tap(find.text('WhatsApp'));
    await tester.pump();
    expect(calls, 1);
    expect(find.textContaining('WhatsApp konnte nicht geöffnet werden'),
        findsNothing);
    available = false;
    await tester.tap(find.text('WhatsApp'));
    await tester.pump();
    expect(find.textContaining('WhatsApp konnte nicht geöffnet werden'),
        findsOneWidget);
  });
}
