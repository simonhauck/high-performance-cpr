import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';

import '../../../support/app_harness.dart';
import '../../../support/fake_clock.dart';

void main() {
  setUpAppHarness();

  testWidgets('stores a completed case in the Einsatzlog across a restart', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übergabe'));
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

    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');

    expect(find.text('Reanimationsfall 25.10.2026, 08:00'), findsOneWidget);
    expect(find.text('CPR 00:00 · ERC 2025'), findsOneWidget);

    await tester.tap(find.text('Reanimationsfall 25.10.2026, 08:00'));
    await tester.pumpAndSettle();
    expect(find.text('Zusammenfassung'), findsOneWidget);
    expect(find.text('Reanimationsfall beendet'), findsOneWidget);

    await pumpApp(tester);
    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');

    expect(find.text('Reanimationsfall 25.10.2026, 08:00'), findsOneWidget);
  });

  testWidgets('groups Einsatzlog entries by day, newest first', (tester) async {
    Future<void> storeEndedCase(DateTime startzeit) async {
      final endedCase = Reanimationsfall.start(
        clock: FakeClock(wallTime: startzeit),
      );
      endedCase.endReanimationsfall(Beendigungsgrund.uebergabe);
      await store.save(endedCase.exportState());
    }

    clock = FakeClock(wallTime: DateTime(2026, 11, 20, 12));
    await storeEndedCase(DateTime(2026, 10, 25, 8));
    await storeEndedCase(DateTime(2026, 11, 19, 18, 30));
    await storeEndedCase(DateTime(2026, 11, 20, 9));
    await pumpApp(tester);
    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');

    final rowsInOrder = [
      'Heute',
      'Reanimationsfall 20.11.2026, 09:00',
      'Gestern',
      'Reanimationsfall 19.11.2026, 18:30',
      '25.10.2026',
      'Reanimationsfall 25.10.2026, 08:00',
    ];
    for (final row in rowsInOrder) {
      expect(find.text(row), findsOneWidget);
    }
    for (var i = 1; i < rowsInOrder.length; i++) {
      expect(
        tester.getTopLeft(find.text(rowsInOrder[i - 1])).dy,
        lessThan(tester.getTopLeft(find.text(rowsInOrder[i])).dy),
        reason: '${rowsInOrder[i - 1]} should be above ${rowsInOrder[i]}',
      );
    }
  });

  testWidgets('marks a mis-started case as Verworfen and retains it in the '
      'Einsatzlog', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await recordSchock(tester);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fall verwerfen'));
    await tester.pumpAndSettle();

    expect(find.text('Reanimationsfall verwerfen?'), findsOneWidget);
    await tester.tap(find.text('Verwerfen'));
    await tester.pumpAndSettle();

    expect(find.text('Jetzt starten'), findsOneWidget);
    expect(find.byTooltip('Reanimationsfall löschen'), findsNothing);

    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');

    expect(find.text('Reanimationsfall 25.10.2026, 08:00'), findsOneWidget);
    expect(find.text('CPR 00:00 · ERC 2025 · Verworfen'), findsOneWidget);

    await tester.tap(find.text('Reanimationsfall 25.10.2026, 08:00'));
    await tester.pumpAndSettle();

    expect(find.text('Reanimationsfall verworfen'), findsOneWidget);
    expect(find.text('Fall verworfen'), findsOneWidget);
    expect(find.text('Schock 1'), findsOneWidget);
  });

  testWidgets('deletes a case only from the Einsatzlog after confirmation', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbruch'));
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

    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');

    await tester.tap(find.byTooltip('Reanimationsfall löschen'));
    await tester.pumpAndSettle();
    expect(find.text('Reanimationsfall löschen?'), findsOneWidget);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(find.text('Reanimationsfall 25.10.2026, 08:00'), findsOneWidget);

    await tester.tap(find.byTooltip('Reanimationsfall löschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();

    expect(
      find.text('Noch keine abgeschlossenen Reanimationsfälle'),
      findsOneWidget,
    );

    await pumpApp(tester);
    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');

    expect(
      find.text('Noch keine abgeschlossenen Reanimationsfälle'),
      findsOneWidget,
    );
  });

  testWidgets('does not list an active case in the Einsatzlog', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');

    expect(
      find.text('Noch keine abgeschlossenen Reanimationsfälle'),
      findsOneWidget,
    );
    expect(find.byTooltip('Reanimationsfall löschen'), findsNothing);

    await tester.tap(
      find
          .descendant(
            of: find.byType(AppBar),
            matching: find.byType(BackButton),
          )
          .hitTestable(),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(wakeLock.enabled, isTrue);
  });
}
