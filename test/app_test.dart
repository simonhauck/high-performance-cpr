import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/einsatzlog/presentation/einsatzlog_page.dart';
import 'package:high_performance_cpr/features/settings/data/disclaimer_store.dart';

import 'support/app_harness.dart';

void main() {
  setUpAppHarness();

  testWidgets('resumes after ROSC, ends with a reason, and shows the summary', (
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

    clock.advance(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Reanimation wieder aufnehmen'));
    await tester.pump();

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);
    expect(find.text('ROSC'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Gabe erfassen').first,
          )
          .onPressed,
      isNotNull,
    );

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();

    expect(find.text('Grund'), findsOneWidget);
    expect(find.text('Übergabe'), findsOneWidget);
    expect(find.text('Abbruch'), findsOneWidget);
    expect(find.text('Sonstiges'), findsOneWidget);

    await tester.tap(find.text('Übergabe'));
    await tester.pumpAndSettle();

    expect(find.text('Zusammenfassung'), findsOneWidget);
    expect(find.text('Reanimationsfall beendet'), findsOneWidget);
    expect(find.text('CPR-Dauer (ohne ROSC)'), findsOneWidget);
    expect(find.text('02:10'), findsOneWidget);
    expect(find.text('ROSC'), findsOneWidget);
    expect(find.text('Reanimationswiederbeginn'), findsOneWidget);
    expect(find.text('Fall beendet: Übergabe'), findsOneWidget);
    expect(find.text('Übergabe'), findsOneWidget);
    expect(find.text('08:00:00'), findsOneWidget);
    expect(find.text('08:00:00 Uhr'), findsOneWidget);
    // Analyse begonnen and ROSC share the same time.
    expect(find.text('08:02:00'), findsNWidgets(2));
    expect(find.text('08:02:30'), findsOneWidget);
    expect(find.text('08:02:40'), findsOneWidget);
    expect(find.text('08:02:40 Uhr'), findsOneWidget);
    expect(wakeLock.enabled, isFalse);
  });

  testWidgets('opens the app menu and closes it on the current destination', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.byTooltip('Menü öffnen'), findsOneWidget);

    await openDrawer(tester);

    expect(
      find.descendant(of: find.byType(Drawer), matching: find.text('HP-CPR')),
      findsOneWidget,
    );
    expect(find.widgetWithText(ListTile, 'Einsatzlog'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Einstellungen'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Rechtliches'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Über'), findsOneWidget);
    expect(
      tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Einstellungen'))
          .selected,
      isFalse,
    );

    await selectFromDrawer(tester, 'Einstellungen');

    expect(find.text('Einstellungen'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);

    await openDrawer(tester);

    expect(
      tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Einstellungen'))
          .selected,
      isTrue,
    );

    await selectFromDrawer(tester, 'Einstellungen');

    expect(find.text('Einstellungen'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('keeps the running Reanimationsfall alive while visiting the '
      'menu', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(seconds: 20));
    await tester.pump(const Duration(milliseconds: 250));

    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einstellungen');

    expect(find.text('Einstellungen'), findsOneWidget);
    expect(wakeLock.enabled, isTrue);

    clock.advance(const Duration(seconds: 15));
    await tester.pump(const Duration(milliseconds: 250));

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
    expect(find.text('00:35'), findsOneWidget);
    expect(wakeLock.enabled, isTrue);
  });

  testWidgets('replaces menu pages so back returns to the first page', (
    tester,
  ) async {
    Future<void> back() async {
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
    }

    await pumpApp(tester);

    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');
    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einstellungen');
    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');

    expect(find.byType(EinsatzlogPage), findsOneWidget);

    await back();

    expect(find.text('Reanimation startet jetzt'), findsOneWidget);
  });

  testWidgets('opens the end drawer from the menu button on a content page '
      'and on the running case', (tester) async {
    await pumpApp(tester);

    await openDrawer(tester);
    await selectFromDrawer(tester, 'Über');
    await openDrawer(tester);

    final width = tester.getSize(find.byType(Scaffold).first).width;
    expect(tester.getTopRight(find.byType(Drawer)).dx, width);

    await tester.tapAt(const Offset(20, 20));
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

    await startNow(tester);
    await openDrawer(tester);

    expect(find.byType(Drawer), findsOneWidget);
    expect(tester.getTopRight(find.byType(Drawer)).dx, width);
  });

  group('Rechtlicher Hinweis', () {
    const text =
        'HP-CPR ist eine Zeit- und Dokumentationshilfe für geschulte '
        'Reanimationsteams. Die App trifft keine Behandlungsentscheidungen '
        'und ersetzt weder Ausbildung noch aktuelle Leitlinien, lokale SOPs '
        'oder die Beurteilung durch das Team. Prüfe alle Zeiten und Hinweise '
        'eigenverantwortlich.';

    testWidgets('shows the notice on first start and blocks outside taps', (
      tester,
    ) async {
      await pumpApp(
        tester,
        disclaimerStore: InMemoryDisclaimerStore(acknowledged: false),
      );

      expect(find.text('Rechtlicher Hinweis'), findsOneWidget);
      expect(find.text(text), findsOneWidget);

      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();

      expect(find.text(text), findsOneWidget);
    });

    testWidgets('persists the acknowledgement across a restart', (
      tester,
    ) async {
      final disclaimerStore = InMemoryDisclaimerStore(acknowledged: false);
      await pumpApp(tester, disclaimerStore: disclaimerStore);

      await tester.tap(find.widgetWithText(FilledButton, 'Verstanden'));
      await tester.pumpAndSettle();

      expect(find.text(text), findsNothing);
      expect(find.text('Jetzt starten'), findsOneWidget);

      await pumpApp(tester, disclaimerStore: disclaimerStore);

      expect(find.text(text), findsNothing);
      expect(find.text('Jetzt starten'), findsOneWidget);
    });

    testWidgets('does not block an active stored case', (tester) async {
      final disclaimerStore = InMemoryDisclaimerStore(acknowledged: false);
      await pumpApp(tester);
      await startNow(tester);

      await pumpApp(tester, disclaimerStore: disclaimerStore);

      expect(find.text(text), findsNothing);
      expect(find.text('Fortsetzen'), findsOneWidget);
      expect(await disclaimerStore.isAcknowledged(), isFalse);
    });

    testWidgets('shows the text on the About page', (tester) async {
      await pumpApp(tester);
      await openDrawer(tester);
      await selectFromDrawer(tester, 'Über');

      expect(find.text('Rechtlicher Hinweis'), findsOneWidget);
      expect(find.text(text), findsOneWidget);
    });
  });
}
