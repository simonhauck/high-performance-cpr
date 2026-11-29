import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';

void main() {
  setUpAppHarness();

  testWidgets('records a general Notiz from Weitere Aktionen', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await openActions(tester);
    await tester.tap(find.text('Notiz'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Patient kalt');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect((await store.load()).single.notizen, hasLength(1));

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbruch'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Notiz: Patient kalt'), 200);
    expect(find.text('Notiz: Patient kalt'), findsOneWidget);
  });

  testWidgets('persists notes from Weitere Aktionen and the Messwerte page', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await openActions(tester);
    await tester.tap(find.text('Notiz'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Erste Notiz');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    await openMesswerte(tester);
    await tester.tap(find.text('Notiz erfassen'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Zweite Notiz');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    await tester.tap(
      find
          .descendant(
            of: find.byType(AppBar),
            matching: find.byType(BackButton),
          )
          .hitTestable(),
    );
    await tester.pumpAndSettle();

    final notes = (await store.load()).single.notizen;
    expect(notes, hasLength(2));
    expect(
      notes.map((notiz) => notiz.text),
      containsAll(['Erste Notiz', 'Zweite Notiz']),
    );
  });
}
