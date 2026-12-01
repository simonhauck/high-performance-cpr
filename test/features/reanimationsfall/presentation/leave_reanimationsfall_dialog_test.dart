import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

  testWidgets('asks before leaving a running case via back', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();

    expect(find.text('Reanimationsfall verlassen?'), findsOneWidget);
    expect(
      find.text(
        'Der Fall läuft weiter und kann auf der Startseite fortgesetzt werden.',
      ),
      findsOneWidget,
    );
    expect(find.text('Abbrechen'), findsOneWidget);
    expect(find.text('Fall beenden'), findsOneWidget);
    expect(find.text('Verlassen'), findsOneWidget);
  });

  testWidgets('asks before leaving a running case via system back', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Reanimationsfall verlassen?'), findsOneWidget);
    expect(find.textContaining('Druckphase ·'), findsOneWidget);
  });

  testWidgets('Abbrechen keeps the running case open', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    expect(find.text('Reanimationsfall verlassen?'), findsNothing);
    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Aktionen'), findsOneWidget);
  });

  testWidgets('Verlassen returns to the start page with the case resumable', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await leaveRunningCase(tester);

    expect(find.text('Aktiver Reanimationsfall'), findsNWidgets(2));
    expect(find.text('Fortsetzen'), findsOneWidget);
  });

  testWidgets('Fall beenden from the leave dialog opens the end dialog', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fall beenden'));
    await tester.pumpAndSettle();

    expect(find.text('Reanimationsfall verlassen?'), findsNothing);
    expect(find.text('Grund'), findsOneWidget);
    expect(find.textContaining('Druckphase ·'), findsOneWidget);
  });

  testWidgets('ending via Aktionen does not show the leave dialog', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await openEndCaseDialog(tester);
    await tester.tap(find.text('Übergabe'));
    await tester.pumpAndSettle();

    expect(find.text('Reanimationsfall verlassen?'), findsNothing);
    expect(find.text('Zusammenfassung'), findsOneWidget);
  });
}
