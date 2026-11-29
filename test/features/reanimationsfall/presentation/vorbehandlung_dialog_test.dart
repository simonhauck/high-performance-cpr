import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/top_notice_banner.dart';

import '../../../support/app_harness.dart';
import '../../../support/medikament_finders.dart';

void main() {
  setUpAppHarness();

  group('Vorbehandlung', () {
    Future<void> saveLaufzeit(WidgetTester tester, String chip) async {
      await answerVorbehandlungJa(tester);
      expect(find.text('Lief bei Übernahme seit'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, chip));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Speichern'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('the prompt saves a Startzeit correction that keeps the '
        'Druckphase countdown and survives a restart', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      clock.advance(const Duration(seconds: 30));
      await tester.pump(const Duration(milliseconds: 250));

      expect(vorbehandlungButton(), findsOneWidget);
      await tester.tap(vorbehandlungButton());
      await tester.pumpAndSettle();
      await answerVorbehandlungJa(tester);
      expect(find.text('Startzeit: 08:00:00 Uhr'), findsOneWidget);
      expect(find.text('Übernahme'), findsNothing);
      await tester.tap(find.text('Zurück'));
      await tester.pumpAndSettle();
      await saveLaufzeit(tester, '5 min');

      // Like the undo notice, the confirmation sits at the top of the case.
      final notice = find.ancestor(
        of: find.text('Vorbehandlung gespeichert'),
        matching: find.byType(TopNoticeBanner),
      );
      expect(notice, findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Rückgängig'), findsNothing);
      expect(
        tester.getRect(notice).top,
        lessThan(tester.getRect(find.text('Aktionen')).top),
      );
      expect(find.text('Startzeit 07:55:00 Uhr'), findsOneWidget);
      expect(find.text('05:30'), findsOneWidget);
      expect(find.text('01:30'), findsOneWidget);
      expect(find.textContaining('Druckphase ·'), findsOneWidget);
      expect(vorbehandlungButton(), findsNothing);
      expect(
        (await store.load()).single.startzeit,
        DateTime(2026, 10, 25, 7, 55),
      );

      await pumpApp(tester);
      expect(find.text('Startzeit 07:55:00 Uhr'), findsOneWidget);
      await tester.tap(find.text('Fortsetzen'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('05:30'), findsOneWidget);
      expect(find.text('01:30'), findsOneWidget);
      expect(vorbehandlungButton(), findsNothing);
    });

    testWidgets('shows the button directly before Aktionen on a new case and '
        'after ROSC, but not once the case has ended', (tester) async {
      await pumpApp(tester);
      await startNow(tester);

      final button = tester.getRect(vorbehandlungButton());
      final aktionen = tester.getRect(find.text('Aktionen'));
      expect(vorbehandlungButton(), findsOneWidget);
      expect(button.right, lessThan(aktionen.left));
      expect(button.center.dy, closeTo(aktionen.center.dy, 4));

      await tester.tap(find.text('Analyse starten'));
      await tester.pump();
      await tester.tap(find.text('ROSC'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ROSC bestätigen'));
      await tester.pumpAndSettle();
      expect(find.text('Kreislauf zurückgekehrt'), findsOneWidget);
      expect(vorbehandlungButton(), findsOneWidget);

      await tester.tap(find.text('Fall beenden'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übergabe'));
      await tester.pumpAndSettle();

      expect(find.text('Zusammenfassung'), findsOneWidget);
      expect(vorbehandlungButton(), findsNothing);
    });

    testWidgets('opens the form from Weitere Aktionen', (tester) async {
      await pumpApp(tester);
      await startNow(tester);

      await openActions(tester);
      final entry = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Vorbehandlung erfassen'),
      );
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      await answerVorbehandlungJa(tester);

      await tester.enterText(
        find.byKey(const ValueKey('vorbehandlung-laufzeit-minuten')),
        '12',
      );
      await tester.pump();
      expect(find.text('Startzeit: 07:48:00 Uhr'), findsOneWidget);
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Speichern'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Startzeit 07:48:00 Uhr'), findsOneWidget);
    });

    testWidgets('opens the form from the Startzeit and Übernahme entries in '
        'the Protokoll, also after the case has ended', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      clock.advance(const Duration(minutes: 1));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(vorbehandlungButton());
      await tester.pumpAndSettle();
      await saveLaufzeit(tester, '2 min');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await openActions(tester);
      await tester.tap(find.text('Protokoll'));
      await tester.pumpAndSettle();

      expect(find.text('Reanimationsfall gestartet'), findsOneWidget);
      expect(find.text('Übernahme'), findsOneWidget);
      await tester.tap(find.text('Übernahme'));
      await tester.pumpAndSettle();
      expect(
        find.text('Lief die Reanimation schon vor der Übernahme?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reanimationsfall gestartet'));
      await tester.pumpAndSettle();
      await saveLaufzeit(tester, '3 min');
      await tester.pumpAndSettle();
      expect(find.text('07:57:00'), findsOneWidget);

      await tester.tap(find.text('Änderungsverlauf'));
      await tester.pumpAndSettle();
      expect(find.text('Reanimationsfall gestartet'), findsNWidgets(2));
      expect(find.text('Korrigiert'), findsWidgets);
      await tester.tap(find.text('Änderungsverlauf'));
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton).first);
      await tester.pumpAndSettle();
      await openEndCaseDialog(tester);
      await tester.tap(find.text('Übergabe'));
      await tester.pumpAndSettle();
      expect(find.text('Zusammenfassung'), findsOneWidget);

      final startzeitEntry = find.text('Reanimationsfall gestartet');
      await tester.scrollUntilVisible(startzeitEntry, 200);
      await tester.pumpAndSettle();
      await tester.tap(startzeitEntry);
      await tester.pumpAndSettle();
      await saveLaufzeit(tester, '10 min');
      await tester.pumpAndSettle();

      final state = (await store.load()).single;
      expect(state.zustand, ReanimationsfallZustand.beendet);
      expect(state.startzeit, DateTime(2026, 10, 25, 7, 50));
    });

    Future<void> tapCount(
      WidgetTester tester,
      String key, [
      int times = 1,
    ]) async {
      final button = find.byKey(ValueKey(key));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      for (var i = 0; i < times; i++) {
        await tester.tap(button);
        await tester.pump();
      }
    }

    Future<void> saveForm(WidgetTester tester) async {
      await tester.tap(find.text('Speichern'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('the form edits the counts and the Notiz, and the Schock chip '
        'and the Adrenalin card use them', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      await tester.tap(vorbehandlungButton());
      await tester.pumpAndSettle();
      await goToVorbehandlungAnzahlen(tester);

      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('vorbehandlung-schocks-wert')),
            )
            .data,
        '0',
      );
      await tapCount(tester, 'vorbehandlung-schocks-mehr', 3);
      await tapCount(tester, 'vorbehandlung-adrenalin-mehr', 2);
      await tapCount(tester, 'vorbehandlung-amiodaron-mehr', 3);
      await tester.ensureVisible(
        find.byKey(const ValueKey('vorbehandlung-notiz')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('vorbehandlung-notiz')),
        'Larynxtubus',
      );
      await tester.pump();
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('vorbehandlung-schocks-wert')),
            )
            .data,
        '3',
      );
      // The two-dose limit caps the Amiodaron count.
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('vorbehandlung-amiodaron-wert')),
            )
            .data,
        '2',
      );
      await tapCount(tester, 'vorbehandlung-schocks-weniger');
      await tapCount(tester, 'vorbehandlung-schocks-mehr');
      await saveForm(tester);

      expect(find.text('Schocks: 3'), findsOneWidget);
      expect(find.text('2 × vor Übernahme'), findsOneWidget);
      expect(find.text('Noch nicht fällig'), findsNothing);
      expect(find.text('Erste Gabe fällig'), findsNothing);
      expect(adrenalinGabe, findsOneWidget);

      // Let the confirmation snackbar disappear from the Aktionen button.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await recordSchock(tester);
      expect(find.text('Schocks: 4'), findsOneWidget);

      await tester.tap(adrenalinGabe);
      await tester.pump();
      expect(find.text('2 × vor Übernahme'), findsNothing);
      expect(find.textContaining('Letzte Gabe'), findsOneWidget);

      final state = (await store.load()).single;
      final korrektur = state.korrekturen
          .whereType<VorbehandlungKorrigiert>()
          .last;
      expect(korrektur.schocks, 3);
      expect(korrektur.adrenalin, 2);
      expect(korrektur.amiodaron, 2);
      expect(korrektur.notiz, 'Larynxtubus');
    });

    testWidgets('lists the Vorbehandlung as its own Protokoll entry that '
        'opens the form prefilled', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      await tester.tap(vorbehandlungButton());
      await tester.pumpAndSettle();
      await goToVorbehandlungAnzahlen(tester);
      await tapCount(tester, 'vorbehandlung-schocks-mehr', 2);
      await tapCount(tester, 'vorbehandlung-amiodaron-mehr');
      await tester.ensureVisible(
        find.byKey(const ValueKey('vorbehandlung-notiz')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('vorbehandlung-notiz')),
        'Larynxtubus',
      );
      await saveForm(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await openActions(tester);
      await tester.tap(find.text('Protokoll'));
      await tester.pumpAndSettle();

      expect(
        find.text('Schocks: 2 · Adrenalin: 0 · Amiodaron: 1\nLarynxtubus'),
        findsOneWidget,
      );
      await tester.tap(find.text('Vorbehandlung'));
      await tester.pumpAndSettle();
      // A recorded Vorbehandlung emphasizes „Ja“.
      expect(find.widgetWithText(FilledButton, 'Ja'), findsOneWidget);
      await goToVorbehandlungAnzahlen(tester);
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('vorbehandlung-schocks-wert')),
            )
            .data,
        '2',
      );
      expect(find.text('Larynxtubus'), findsOneWidget);
    });

    testWidgets('„Nein“ saves no Vorbehandlung and hides the button', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);
      await tester.tap(vorbehandlungButton());
      await tester.pumpAndSettle();

      expect(find.text('Schritt 1 von 3'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Ja'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('vorbehandlung-nein')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Vorbehandlung gespeichert'), findsOneWidget);
      expect(vorbehandlungButton(), findsNothing);
      expect(find.text('Schocks: 0'), findsOneWidget);
      final state = (await store.load()).single;
      expect(state.startzeit, DateTime(2026, 10, 25, 8));
      final korrektur = state.korrekturen
          .whereType<VorbehandlungKorrigiert>()
          .last;
      expect(korrektur.schocks, 0);
      expect(korrektur.adrenalin, 0);
      expect(korrektur.amiodaron, 0);
      expect(korrektur.notiz, isNull);
    });

    testWidgets('steps back and forth and keeps the entered values', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);
      await tester.tap(vorbehandlungButton());
      await tester.pumpAndSettle();
      await answerVorbehandlungJa(tester);

      expect(find.text('Schritt 2 von 3'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, '3 min'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();

      expect(find.text('Schritt 3 von 3'), findsOneWidget);
      await tapCount(tester, 'vorbehandlung-schocks-mehr', 2);
      await tester.tap(find.text('Zurück'));
      await tester.pumpAndSettle();

      expect(find.text('Startzeit: 07:57:00 Uhr'), findsOneWidget);
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('vorbehandlung-schocks-wert')),
            )
            .data,
        '2',
      );
      await saveForm(tester);

      expect(find.text('Startzeit 07:57:00 Uhr'), findsOneWidget);
      expect(find.text('Schocks: 2'), findsOneWidget);
    });
  });
}
