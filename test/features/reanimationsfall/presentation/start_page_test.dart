import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/settings/data/disclaimer_store.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

  testWidgets('offers only Jetzt starten on the start page', (tester) async {
    await pumpApp(tester);

    expect(find.text('HP-CPR'), findsNothing);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('High-Performance CPR'), findsOneWidget);
    expect(find.text('Neuer Reanimationsfall'), findsNothing);
    expect(find.text('Aktiver Reanimationsfall'), findsNothing);
    expect(find.byIcon(Icons.play_circle_outline), findsNothing);
    expect(find.text('Reanimation startet jetzt'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Jetzt starten'), findsOneWidget);
    expect(find.text('ERC 2025'), findsOneWidget);
    expect(find.text('Laufende Reanimation'), findsNothing);
    expect(find.text('Eigene Startzeit'), findsNothing);
    expect(find.text('Minuten seit Beginn'), findsNothing);
  });

  testWidgets('shows the icon, the app name and the active case title once '
      'when a case is stored', (tester) async {
    await pumpApp(tester);
    await startNow(tester);
    await pumpApp(tester);

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('High-Performance CPR'), findsOneWidget);
    expect(find.text('Neuer Reanimationsfall'), findsNothing);
    expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);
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

  testWidgets('shows the Rechtlicher Hinweis on the first start', (
    tester,
  ) async {
    await pumpApp(
      tester,
      disclaimerStore: InMemoryDisclaimerStore(acknowledged: false),
    );

    expect(find.text('Rechtlicher Hinweis'), findsOneWidget);
  });

  testWidgets('skips the first-start dialogs when the flag is off', (
    tester,
  ) async {
    final disclaimerStore = InMemoryDisclaimerStore(acknowledged: false);
    await pumpApp(
      tester,
      disclaimerStore: disclaimerStore,
      showFirstStartDialogs: false,
    );

    expect(find.text('Rechtlicher Hinweis'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Jetzt starten'), findsOneWidget);
    expect(await disclaimerStore.isAcknowledged(), isFalse);
  });
}
