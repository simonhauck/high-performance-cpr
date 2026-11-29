import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

  testWidgets('offers only Jetzt starten on the start page', (tester) async {
    await pumpApp(tester);

    expect(find.text('HP-CPR'), findsOneWidget);
    expect(find.text('Neuer Reanimationsfall'), findsOneWidget);
    expect(find.text('Reanimation startet jetzt'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Jetzt starten'), findsOneWidget);
    expect(find.text('ERC 2025'), findsOneWidget);
    expect(find.text('Laufende Reanimation'), findsNothing);
    expect(find.text('Eigene Startzeit'), findsNothing);
    expect(find.text('Minuten seit Beginn'), findsNothing);
  });

  testWidgets('starting immediately records time zero and starts the '
      'Druckphase at 2:00', (tester) async {
    await pumpApp(tester);

    await startNow(tester);

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Reanimationsdauer'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Nächste Analyse'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);
    expect(find.byIcon(Icons.bolt), findsOneWidget);
    expect(wakeLock.enabled, isTrue);
  });
}
