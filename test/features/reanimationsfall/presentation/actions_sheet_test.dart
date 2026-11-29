import 'package:flutter_test/flutter_test.dart';

import '../../../support/app_harness.dart';
import '../../../support/medikament_finders.dart';

void main() {
  setUpAppHarness();

  testWidgets('restarts the Druckphase from Weitere Aktionen and keeps the '
      'medication timer', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(adrenalinGabe);
    await tester.pump();
    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 250));

    await openActions(tester);
    expect(find.text('Letzten Schock korrigieren'), findsNothing);
    expect(find.text('Letzten Schock rückgängig'), findsNothing);
    await tester.tap(find.text('Druckphase neu starten'));
    await tester.pumpAndSettle();

    expect(find.text('01:00'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 01:00'), findsOneWidget);
    expect(find.text('wartet'), findsOneWidget);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fällig'), findsOneWidget);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbruch'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Druckphase neu gestartet'), 200);
    expect(find.text('Druckphase neu gestartet'), findsOneWidget);
  });

  testWidgets('records a Schock in the Druckphase without pausing the cycle', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);
    expect(find.text('Schocks: 0'), findsOneWidget);

    clock.advance(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('01:30'), findsOneWidget);

    await recordSchock(tester);

    expect(find.text('Schocks: 1'), findsOneWidget);
    expect(find.text('Weitere Aktionen'), findsNothing);
    expect(find.text('CPR fortsetzen'), findsNothing);
    expect(find.text('Schock 1 erfasst'), findsNothing);
    expect(find.text('Analyse starten'), findsOneWidget);

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('01:20'), findsOneWidget);
    expect(find.text('Nächste Analyse'), findsOneWidget);
  });

  testWidgets('shows Messwerte and Notiz but no Schock in the ROSC actions', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('ROSC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROSC bestätigen'));
    await tester.pumpAndSettle();

    await openActions(tester);
    expect(find.text('Messwerte'), findsOneWidget);
    expect(find.text('Notiz'), findsOneWidget);
    expect(find.text('Schock erfassen'), findsNothing);
    expect(find.text('Druckphase neu starten'), findsNothing);
  });
}
