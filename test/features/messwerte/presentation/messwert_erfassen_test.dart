import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

  testWidgets('integer Messwert fields reject non-digits', (tester) async {
    await pumpApp(tester);
    await startNow(tester);
    await openMesswerte(tester);
    await openMesswertDialog(tester, 'Blutzucker');

    final field = find.byType(TextFormField).first;
    await tester.enterText(field, 'a1-.,2');
    expect(tester.widget<TextFormField>(field).controller!.text, '12');
  });

  testWidgets('does not show Messwerte in the drawer during a case', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);
    await openDrawer(tester);

    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Messwerte'),
      ),
      findsNothing,
    );
  });

  testWidgets('keeps the timer running while Messwerte is open', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(seconds: 20));
    await tester.pump(const Duration(milliseconds: 250));
    await openMesswerte(tester);

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));

    await tester.tap(
      find
          .descendant(
            of: find.byType(AppBar),
            matching: find.byType(BackButton),
          )
          .hitTestable(),
    );
    await tester.pumpAndSettle();

    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('01:30'), findsOneWidget);
  });

  testWidgets('records all four Messwerte and a note from the active case', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    await openMesswerte(tester);

    expect(find.text('Noch keine Messwerte'), findsOneWidget);
    expect(find.text('Noch keine Notizen'), findsOneWidget);

    await openMesswertDialog(tester, 'Temperatur');
    await tester.enterText(find.byType(TextFormField).at(0), '36,5');
    await tester.enterText(find.byType(TextFormField).at(1), 'rektal');
    await saveMesswert(tester);

    expect(find.text('36,5 °C'), findsOneWidget);
    expect(find.textContaining('rektal'), findsOneWidget);

    await openMesswertDialog(tester, 'Blutdruck');
    await tester.enterText(find.byType(TextFormField).at(0), '120');
    await tester.enterText(find.byType(TextFormField).at(1), '80');
    await saveMesswert(tester);

    expect(find.text('120/80 mmHg'), findsOneWidget);

    await openMesswertDialog(tester, 'Blutzucker');
    await tester.enterText(find.byType(TextFormField).at(0), '100');
    await saveMesswert(tester);

    expect(find.text('100 mg/dL'), findsOneWidget);

    await openMesswertDialog(tester, 'Herzfrequenz');
    await tester.enterText(find.byType(TextFormField).at(0), '88');
    await saveMesswert(tester);

    expect(find.text('88 /min'), findsOneWidget);

    await tester.tap(find.text('Notiz erfassen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextFormField), 'Patient kalt');
    await tester.tap(find.text('Speichern'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.scrollUntilVisible(find.text('Patient kalt'), 200);
    expect(find.text('Patient kalt'), findsOneWidget);
  });

  testWidgets('persists Messwerte with the active case across a restart', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);
    await openMesswerte(tester);

    await openMesswertDialog(tester, 'Herzfrequenz');
    await tester.enterText(find.byType(TextFormField).at(0), '90');
    await saveMesswert(tester);

    await pumpApp(tester);
    await tester.tap(find.text('Fortsetzen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await openMesswerte(tester);

    expect(find.text('90 /min'), findsOneWidget);
  });
}
