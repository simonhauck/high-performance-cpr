import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

  testWidgets('records an AED advisory from the inlined Analysephase choices', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    await tester.tap(find.text('Nicht schockbar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unbekannt (AED)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Nächste Analyse'), findsOneWidget);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbruch'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Rhythmusanalyse: Nicht schockbar – Unbekannt (AED)'),
      200,
    );
    expect(
      find.text('Rhythmusanalyse: Nicht schockbar – Unbekannt (AED)'),
      findsOneWidget,
    );
  });

  testWidgets('enters the Analysephase from the due Druckphase and pauses the '
      'compression timer', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    expect(find.textContaining('Analysephase ·'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);

    clock.advance(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('00:06'), findsOneWidget);
    expect(find.text('Pause über 5 s – CPR fortsetzen'), findsOneWidget);
  });

  testWidgets('records a Rhythmusanalyse result and starts a fresh Druckphase '
      'automatically', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    await tester.tap(find.text('Schockbar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kammerflimmern (VF)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nein'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Nächste Analyse'), findsOneWidget);
    expect(find.text('02:00'), findsNWidgets(2));
  });

  testWidgets('starts the Rhythmusanalyse at the rhythm step without a back '
      'arrow and steps back from the Schock question', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    await tester.tap(find.text('Schockbar'));
    await tester.pumpAndSettle();

    expect(find.text('Rhythmus'), findsOneWidget);
    expect(find.text('Rhythmusart'), findsNothing);
    expect(find.text('Kammerflimmern (VF)'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byIcon(Icons.arrow_back),
      ),
      findsNothing,
    );

    await tester.tap(find.text('Kammerflimmern (VF)'));
    await tester.pumpAndSettle();
    expect(find.text('Schock abgegeben?'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byIcon(Icons.arrow_back),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Schock abgegeben?'), findsNothing);
    expect(find.text('Kammerflimmern (VF)'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byIcon(Icons.arrow_back),
      ),
      findsNothing,
    );
  });

  testWidgets('records a non-shockable rhythm directly from the rhythm step', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    await tester.tap(find.text('Nicht schockbar'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byIcon(Icons.arrow_back),
      ),
      findsNothing,
    );
    await tester.tap(find.text('Asystolie'));
    await tester.pumpAndSettle();

    expect(find.text('Schock abgegeben?'), findsNothing);
    expect(find.textContaining('Druckphase ·'), findsOneWidget);
  });

  testWidgets('records a confirmed Schock from the wizard and resumes', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    await tester.tap(find.text('Schockbar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kammerflimmern (VF)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ja'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Schocks: 1'), findsOneWidget);
    expect(find.text('02:00'), findsNWidgets(2));
    expect(find.text('CPR fortsetzen'), findsNothing);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbruch'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Schock 1'), 200);
    expect(find.text('Schock 1'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Rhythmusanalyse: Schockbar – Kammerflimmern (VF)'),
      200,
    );
    expect(
      find.text('Rhythmusanalyse: Schockbar – Kammerflimmern (VF)'),
      findsOneWidget,
    );
  });

  testWidgets('cancels the ROSC confirmation without recording ROSC', (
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

    expect(find.text('ROSC bestätigen?'), findsOneWidget);
    await tester.tap(find.text('Abbrechen').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Analysephase ·'), findsOneWidget);
    expect(find.text('Schockbar'), findsOneWidget);
    expect(find.text('Kreislauf zurückgekehrt'), findsNothing);
  });

  testWidgets('records Unklar and resumes without a note prompt', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    await tester.tap(find.text('Unklar'));
    await tester.pumpAndSettle();

    expect(find.text('Notiz zur Rhythmusanalyse'), findsNothing);
    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Nächste Analyse'), findsOneWidget);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbruch'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Rhythmusanalyse: Unklar'), 200);
    expect(find.text('Rhythmusanalyse: Unklar'), findsOneWidget);
  });

  testWidgets('records a non-shockable rhythm and ROSC from the guided '
      'dialog', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    await tester.tap(find.text('Nicht schockbar'));
    await tester.pumpAndSettle();

    expect(find.text('Asystolie'), findsOneWidget);
    expect(find.text('PEA'), findsOneWidget);
    expect(find.text('Unbekannt (AED)'), findsOneWidget);

    await tester.tap(find.text('Asystolie'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Ergebnis: Nicht schockbar – Asystolie'), findsNothing);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    await tester.tap(find.text('ROSC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROSC bestätigen'));
    await tester.pumpAndSettle();

    expect(find.text('ROSC'), findsWidgets);
    expect(find.text('Kreislauf zurückgekehrt'), findsOneWidget);
    expect(find.text('Reanimation wieder aufnehmen'), findsOneWidget);
    expect(find.text('Fall beenden'), findsOneWidget);
    expect(find.text('Zusammenfassung'), findsNothing);
  });

  testWidgets('records a shockable result, resumes automatically, and keeps '
      'the manual Schock available', (tester) async {
    await pumpApp(tester);
    await startNow(tester);
    expect(find.text('Schocks: 0'), findsOneWidget);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    expect(find.text('Schocks: 0'), findsOneWidget);

    await tester.tap(find.text('Schockbar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kammerflimmern (VF)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nein'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Nächste Analyse'), findsOneWidget);
    expect(find.text('CPR fortsetzen'), findsNothing);

    await recordSchock(tester);
    expect(find.text('Schocks: 1'), findsOneWidget);
    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('CPR fortsetzen'), findsNothing);
  });
}
