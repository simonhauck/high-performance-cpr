import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

  testWidgets('does not offer Nicht abgeschlossen as a reason', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await openEndCaseDialog(tester);

    expect(find.text('Übergabe'), findsOneWidget);
    expect(find.text('Abbruch'), findsOneWidget);
    expect(find.text('Sonstiges'), findsOneWidget);
    expect(find.text('Nicht abgeschlossen'), findsNothing);
  });

  testWidgets('cancels or confirms ending a running case', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Zusammenfassung'), findsNothing);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbruch'));
    await tester.pumpAndSettle();

    expect(find.text('Zusammenfassung'), findsOneWidget);
    expect(find.text('Fall beendet: Abbruch'), findsOneWidget);
    expect(wakeLock.enabled, isFalse);

    await tester.tap(
      find
          .descendant(
            of: find.byType(AppBar),
            matching: find.byType(BackButton),
          )
          .hitTestable(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reanimation startet jetzt'), findsOneWidget);
  });

  testWidgets('shows Fall verwerfen in the end dialog content, not actions', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();

    final discard = find.widgetWithText(OutlinedButton, 'Fall verwerfen');
    expect(discard, findsOneWidget);
    expect(find.byType(Divider), findsWidgets);
    final actionButtons = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextButton),
    );
    expect(actionButtons, findsOneWidget);
    expect(
      find.descendant(of: actionButtons, matching: find.text('Abbrechen')),
      findsOneWidget,
    );

    await tester.tap(discard);
    await tester.pumpAndSettle();
    expect(find.text('Reanimationsfall verwerfen?'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Verwerfen'), findsOneWidget);
  });

  testWidgets('ends the Reanimationsfall from Weitere Aktionen', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await openActions(tester);
    expect(find.text('Fall beenden'), findsOneWidget);

    await tester.ensureVisible(find.text('Fall beenden'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fall beenden'));
    await tester.pumpAndSettle();

    expect(find.text('Grund'), findsOneWidget);
    await tester.tap(find.text('Übergabe'));
    await tester.pumpAndSettle();

    expect(find.text('Zusammenfassung'), findsOneWidget);
    expect(find.text('Fall beendet: Übergabe'), findsOneWidget);
    expect(wakeLock.enabled, isFalse);
  });
}
