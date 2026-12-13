import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getraenke_zustellung/models/tour_models.dart';
import 'package:getraenke_zustellung/providers/tour_provider.dart';
import 'package:getraenke_zustellung/screens/dashboard_screen.dart';
import 'package:provider/provider.dart';

class _DashboardTourProvider extends TourProvider {
  @override
  Tour? get aktuelleTour => Tour(
        tourId: 'test',
        datum: '2026-12-07',
        fahrerNummer: '999',
        fahrerName: 'Max Mustermann',
        abfahrtCheckOk: true,
        auftraege: [],
      );
}

void main() {
  for (final textScale in [1.0, 1.3]) {
    testWidgets('Dashboard tiles fit on a phone at text scale $textScale',
        (tester) async {
      tester.view.physicalSize = const Size(384, 832);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ChangeNotifierProvider<TourProvider>(
          create: (_) => _DashboardTourProvider(),
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  }
}
