import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/settings/data/disclaimer_store.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';

import '../../../support/app_harness.dart';
import '../../../support/fake_app_updater.dart';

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

  /// Leaves a case with one Schock after 7 minutes on the start page of a
  /// freshly started app, 08:00 Startzeit.
  Future<void> storeCaseWithSchock(WidgetTester tester) async {
    await pumpApp(tester);
    await startNow(tester);
    clock.advance(const Duration(minutes: 7));
    await recordSchock(tester);
    await waitForUndoToHide(tester);
    await pumpApp(tester);
  }

  Future<List<ReanimationsfallState>> storedStates() => store.load();

  group('Neuen Fall starten', () {
    testWidgets('offers the secondary button below Fortsetzen', (tester) async {
      await storeCaseWithSchock(tester);

      expect(find.widgetWithText(FilledButton, 'Fortsetzen'), findsOneWidget);
      expect(
        find.widgetWithText(OutlinedButton, 'Neuen Fall starten'),
        findsOneWidget,
      );
    });

    testWidgets('shows Startzeit and last Protokolleintrag in the dialog and '
        'keeps the case on Abbrechen', (tester) async {
      await storeCaseWithSchock(tester);

      await tester.tap(find.text('Neuen Fall starten'));
      await tester.pumpAndSettle();

      expect(
        find.text('Laufenden Fall beenden und neuen Fall starten?'),
        findsOneWidget,
      );
      expect(find.text('Startzeit 08:00:00 Uhr'), findsWidgets);
      expect(
        find.text('Letzter Protokolleintrag 08:07:00 Uhr'),
        findsOneWidget,
      );

      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);
      final states = await storedStates();
      expect(states.single.zustand, ReanimationsfallZustand.laufend);
    });

    testWidgets('ends the old case as Nicht abgeschlossen at its last entry '
        'and opens a new case', (tester) async {
      await storeCaseWithSchock(tester);
      clock.advance(const Duration(minutes: 30));

      await tester.tap(find.text('Neuen Fall starten'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beenden und neu starten'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.textContaining('Druckphase ·'), findsOneWidget);
      final states = await storedStates();
      expect(states, hasLength(2));
      final old = states.firstWhere(
        (s) => s.zustand == ReanimationsfallZustand.beendet,
      );
      expect(old.ende!.grund, Beendigungsgrund.nichtAbgeschlossen);
      expect(old.ende!.zeitpunkt, const Duration(minutes: 7));
      expect(
        states.where((s) => s.zustand == ReanimationsfallZustand.laufend),
        hasLength(1),
      );
    });

    testWidgets('starts the new case in Demo-Modus when the setting is on', (
      tester,
    ) async {
      await storeCaseWithSchock(tester);
      await pumpApp(tester, settings: AppSettings()..demoMode = true);
      await tester.tap(find.text('Neuen Fall starten'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beenden und neu starten'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final states = await storedStates();
      final neu = states.firstWhere(
        (s) => s.zustand == ReanimationsfallZustand.laufend,
      );
      expect(neu.demoMode, isTrue);
    });

    testWidgets('shows the reason in the Einsatzlog summary', (tester) async {
      await storeCaseWithSchock(tester);
      await tester.tap(find.text('Neuen Fall starten'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beenden und neu starten'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await leaveRunningCase(tester);

      await openDrawer(tester);
      await selectFromDrawer(tester, 'Einsatzlog');
      await tester.tap(find.text('Reanimationsfall 25.10.2026, 08:00'));
      await tester.pumpAndSettle();

      expect(find.text('Nicht abgeschlossen'), findsWidgets);
    });
  });

  group('Automatisches Beenden nach Inaktivität', () {
    testWidgets('ends a case idle for more than two hours on app start '
        'without a notice', (tester) async {
      await storeCaseWithSchock(tester);
      clock.advance(const Duration(hours: 2, seconds: 1));

      await pumpApp(tester);

      expect(find.text('Jetzt starten'), findsOneWidget);
      expect(find.text('Aktiver Reanimationsfall'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      final state = (await storedStates()).single;
      expect(state.zustand, ReanimationsfallZustand.beendet);
      expect(state.ende!.grund, Beendigungsgrund.nichtAbgeschlossen);
      expect(state.ende!.zeitpunkt, const Duration(minutes: 7));
    });

    testWidgets('keeps a case idle for exactly two hours', (tester) async {
      await storeCaseWithSchock(tester);
      clock.advance(const Duration(hours: 2));

      await pumpApp(tester);

      expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);
    });

    testWidgets('ends a case in ROSC', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      clock.advance(const Duration(minutes: 3));
      await tester.tap(find.text('Analyse starten'));
      await tester.pump();
      await tester.tap(find.text('ROSC'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ROSC bestätigen'));
      await tester.pumpAndSettle();
      await pumpApp(tester);
      clock.advance(const Duration(hours: 3));

      await pumpApp(tester);

      expect(find.text('Jetzt starten'), findsOneWidget);
      final state = (await storedStates()).single;
      expect(state.ende!.grund, Beendigungsgrund.nichtAbgeschlossen);
    });

    testWidgets('checks when returning from the case screen', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      clock.advance(const Duration(minutes: 1));
      await recordSchock(tester);
      clock.advance(const Duration(hours: 2, seconds: 1));

      await leaveRunningCase(tester);

      expect(find.text('Jetzt starten'), findsOneWidget);
      final state = (await storedStates()).single;
      expect(state.ende!.grund, Beendigungsgrund.nichtAbgeschlossen);
      expect(state.ende!.zeitpunkt, const Duration(minutes: 1));
    });

    testWidgets('checks when the app resumes on the start page', (
      tester,
    ) async {
      await storeCaseWithSchock(tester);
      expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);

      clock.advance(const Duration(hours: 2, seconds: 1));
      await resumeApp(tester);

      expect(find.text('Jetzt starten'), findsOneWidget);
      expect(find.text('Aktiver Reanimationsfall'), findsNothing);
    });

    testWidgets('does not check while the case screen is open', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      clock.advance(const Duration(hours: 3));

      await resumeApp(tester);

      expect(find.textContaining('Druckphase ·'), findsOneWidget);
      final state = (await storedStates()).single;
      expect(state.zustand, ReanimationsfallZustand.laufend);
    });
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

  group('Update-Hinweis', () {
    const notice = 'Neue Version verfügbar';
    const action = 'Jetzt neu starten';

    testWidgets('shows on the start page when a new version is waiting', (
      tester,
    ) async {
      await pumpApp(tester, appUpdater: FakeAppUpdater(isUpdateReady: true));

      expect(find.text(notice), findsOneWidget);
      expect(find.widgetWithText(SnackBarAction, action), findsOneWidget);
    });

    testWidgets('shows when a new version arrives on the start page', (
      tester,
    ) async {
      final updater = FakeAppUpdater();
      await pumpApp(tester, appUpdater: updater);
      expect(find.text(notice), findsNothing);

      updater.isUpdateReady = true;
      await tester.pumpAndSettle();

      expect(find.text(notice), findsOneWidget);
    });

    testWidgets('the action applies the update', (tester) async {
      final updater = FakeAppUpdater(isUpdateReady: true);
      await pumpApp(tester, appUpdater: updater);

      await tester.tap(find.text(action));
      await tester.pumpAndSettle();

      expect(updater.applyCount, 1);
    });

    testWidgets('hides when a Reanimationsfall starts', (tester) async {
      await pumpApp(tester, appUpdater: FakeAppUpdater(isUpdateReady: true));
      expect(find.text(notice), findsOneWidget);

      await startNow(tester);

      expect(find.text(notice), findsNothing);
    });

    testWidgets('waits during a running Reanimationsfall until it is over', (
      tester,
    ) async {
      final updater = FakeAppUpdater();
      await pumpApp(tester, appUpdater: updater);
      await startNow(tester);

      updater.isUpdateReady = true;
      await tester.pumpAndSettle();
      expect(find.text(notice), findsNothing);

      await openEndCaseDialog(tester);
      await tester.tap(find.text('Abbruch'));
      await tester.pumpAndSettle();
      expect(find.text('Zusammenfassung'), findsOneWidget);
      expect(find.text(notice), findsNothing);

      await tester.tap(
        find
            .descendant(
              of: find.byType(AppBar),
              matching: find.byType(BackButton),
            )
            .hitTestable(),
      );
      await tester.pumpAndSettle();

      expect(find.text(notice), findsOneWidget);
    });

    testWidgets('does not show while a Reanimationsfall is active', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);
      await pumpApp(tester, appUpdater: FakeAppUpdater(isUpdateReady: true));

      expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);
      expect(find.text(notice), findsNothing);
    });

    testWidgets('comes back on resume after it was closed', (tester) async {
      await pumpApp(tester, appUpdater: FakeAppUpdater(isUpdateReady: true));

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text(notice), findsNothing);

      await resumeApp(tester);

      expect(find.text(notice), findsOneWidget);
    });
  });
}
