import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/models/tour_models.dart';
import 'package:getraenke_zustellung/providers/tour_provider.dart';
import 'package:getraenke_zustellung/screens/tagesabschluss_screen.dart';
import 'package:provider/provider.dart';

class _TagesabschlussTourProvider extends TourProvider {
  @override
  Tour? get aktuelleTour => Tour(
        tourId: 'test',
        datum: '2026-12-08',
        fahrerNummer: '999',
        fahrerName: 'Max Mustermann',
        auftraege: [],
      );
}

void main() {
  testWidgets('Export button uses readable white foreground', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<TourProvider>(
        create: (_) => _TagesabschlussTourProvider(),
        child: const MaterialApp(home: TagesabschlussScreen()),
      ),
    );

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(
      button.style!.foregroundColor!.resolve({}),
      Colors.white,
    );
    expect(tester.takeException(), isNull);
  });
}
