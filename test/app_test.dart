import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:high_performance_cpr/app.dart';
import 'package:high_performance_cpr/features/about/presentation/about_page.dart';
import 'package:high_performance_cpr/features/einsatzlog/presentation/einsatzlog_page.dart';
import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_store.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/phase_action_bar.dart';
import 'package:high_performance_cpr/features/settings/data/disclaimer_store.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/features/tutorial/data/tutorial_store.dart';
import 'package:high_performance_cpr/ui/theme/due_colors.dart';

import 'support/fake_clock.dart';
import 'support/fake_vibrator.dart';
import 'support/fake_wake_lock.dart';
import 'support/medikament_finders.dart';
import 'support/roboto_font.dart';

void main() {
  setUpAll(loadRobotoFont);

  late FakeClock clock;
  late FakeWakeLock wakeLock;
  late FakeVibrator vibrator;
  late InMemoryReanimationsfallStore store;

  setUp(() {
    clock = FakeClock(wallTime: DateTime(2026, 10, 25, 8));
    wakeLock = FakeWakeLock();
    vibrator = FakeVibrator();
    store = InMemoryReanimationsfallStore();
    PackageInfo.setMockInitialValues(
      appName: 'HP-CPR',
      packageName: 'io.github.simonhauck.highperformancecpr',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Menü öffnen').hitTestable().first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> selectFromDrawer(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text(label)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    AppSettings? settings,
    ReanimationsfallStore? appStore,
    DisclaimerStore? disclaimerStore,
  }) async {
    await tester.pumpWidget(
      HpCprApp(
        key: UniqueKey(),
        clock: clock,
        settings: settings,
        wakeLock: wakeLock,
        vibrator: vibrator,
        store: appStore ?? store,
        disclaimerStore: disclaimerStore ?? InMemoryDisclaimerStore(),
        tutorialStore: InMemoryTutorialStore(seen: true),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectInsideViewport(WidgetTester tester, Finder finder) {
    final rect = tester.getRect(finder);
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    final padding = tester.view.padding;
    final top = padding.top / tester.view.devicePixelRatio;
    final bottom = size.height - padding.bottom / tester.view.devicePixelRatio;

    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.top, greaterThanOrEqualTo(top));
    expect(rect.right, lessThanOrEqualTo(size.width));
    expect(rect.bottom, lessThanOrEqualTo(bottom));
  }

  Future<void> startNow(WidgetTester tester) async {
    await tester.tap(find.text('Jetzt starten'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  // The action-bar button, not the entry in Weitere Aktionen.
  Finder vorbehandlungButton() => find.descendant(
    of: find.byType(PhaseActionRow),
    matching: find.text('Vorbehandlung erfassen'),
  );

  Future<void> openActions(WidgetTester tester) async {
    await tester.tap(find.text('Aktionen'));
    await tester.pumpAndSettle();
  }

  Future<void> openEndCaseDialog(WidgetTester tester) async {
    await openActions(tester);
    final endCase = find.text('Fall beenden');
    await tester.ensureVisible(endCase);
    await tester.pumpAndSettle();
    await tester.tap(endCase);
    await tester.pumpAndSettle();
  }

  /// Waits until the undo notice of the last one-tap entry has hidden.
  Future<void> waitForUndoToHide(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  }

  Future<void> leaveRunningCase(WidgetTester tester) async {
    // The undo notice covers the header right after a one-tap entry.
    await waitForUndoToHide(tester);
    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verlassen'));
    await tester.pumpAndSettle();
  }

  Future<void> recordSchock(WidgetTester tester) async {
    await openActions(tester);
    await tester.scrollUntilVisible(
      find.text('Schock erfassen'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Schock erfassen'));
    await tester.pumpAndSettle();
  }

  testWidgets('offers only Jetzt starten on the start page', (tester) async {
    await pumpApp(tester);

    expect(find.text('HP-CPR'), findsOneWidget);
    expect(find.text('Neuer Reanimationsfall'), findsOneWidget);
    expect(find.text('Reanimation startet jetzt'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Jetzt starten'), findsOneWidget);
    expect(find.text('ERC 2025'), findsOneWidget);
    expect(find.text('Laufende Reanimation'), findsNothing);
    expect(find.text('Eigene Startzeit'), findsNothing);
    expect(find.text('Minuten seit Beginn'), findsNothing);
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

  testWidgets('shows the phase strip, the shock count, and Weitere Aktionen', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    expect(
      find.text('Druckphase · Jetzt 2 Minuten komprimieren'),
      findsOneWidget,
    );
    expect(find.text('Schocks: 0'), findsOneWidget);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Druckphase · Analyse jetzt starten'), findsOneWidget);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    expect(find.text('Analysephase · Jetzt Rhythmus prüfen'), findsOneWidget);
    expect(find.text('Schockbar'), findsOneWidget);
    expect(find.text('Nicht schockbar'), findsOneWidget);
    expect(find.text('ROSC'), findsOneWidget);
    expect(find.text('Unklar'), findsOneWidget);
    expect(find.text('Überspringen'), findsNothing);
    expect(find.byIcon(Icons.bolt), findsNWidgets(2));
    expect(find.byIcon(Icons.flash_off), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.question_mark), findsOneWidget);
    expect(find.text('Aktionen'), findsOneWidget);
    expect(find.text('Schock (0)'), findsNothing);

    await openActions(tester);
    expect(find.text('Weitere Aktionen'), findsOneWidget);
    expect(find.text('Erfassen'), findsOneWidget);
    expect(find.text('Ansehen'), findsOneWidget);
    expect(find.text('Messwerte'), findsOneWidget);
    expect(find.text('Notiz'), findsOneWidget);
    expect(find.text('Schock erfassen'), findsOneWidget);
    final erfassenTop = tester.getTopLeft(find.text('Erfassen')).dy;
    final messwerteTop = tester.getTopLeft(find.text('Messwerte')).dy;
    final ansehenTop = tester.getTopLeft(find.text('Ansehen')).dy;
    expect(messwerteTop, greaterThan(erfassenTop));
    expect(messwerteTop, lessThan(ansehenTop));
    expect(find.text('Druckphase neu starten'), findsNothing);
    expect(find.text('Letzten Schock korrigieren'), findsNothing);
    expect(find.text('Letzten Schock rückgängig'), findsNothing);
  });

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

  testWidgets('counts the Druckphase down and the Reanimationsdauer up', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('01:30'), findsOneWidget);
    expect(find.text('00:30'), findsOneWidget);
  });

  testWidgets('shows Analyse fällig at 0:00 and counts the overdue time up', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Analyse fällig'), findsOneWidget);
    expect(find.text('+00:00'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);

    clock.advance(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Analyse fällig'), findsOneWidget);
    expect(find.text('+00:05'), findsOneWidget);
    expect(find.text('02:05'), findsOneWidget);
  });

  testWidgets('uses the due color for due states and error only for overdue', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    Color? badgeColorOf(String text) {
      final badge = tester.widget<DecoratedBox>(
        find
            .ancestor(of: find.text(text), matching: find.byType(DecoratedBox))
            .first,
      );
      return (badge.decoration as BoxDecoration).color;
    }

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    expect(colorOf('Analyse fällig'), DueColors.light.onDueContainer);

    await tester.tap(adrenalinGabe);
    await tester.pump();
    clock.advance(const Duration(minutes: 3));
    await tester.pump(const Duration(milliseconds: 250));
    expect(badgeColorOf('fällig'), DueColors.light.due);
    expect(colorOf('fällig'), DueColors.light.onDue);

    clock.advance(const Duration(minutes: 2, seconds: 1));
    await tester.pump(const Duration(milliseconds: 250));
    final scheme = Theme.of(tester.element(find.text('überfällig')))
        .colorScheme;
    expect(badgeColorOf('überfällig'), scheme.error);
    expect(colorOf('überfällig'), scheme.onError);
    expect(scheme.primary, isNot(scheme.error));
  });

  testWidgets('keeps the manual Analyse starten action available before it is'
      'due', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    expect(find.text('Analyse starten'), findsOneWidget);

    clock.advance(const Duration(minutes: 1, seconds: 50));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Analyse starten'), findsOneWidget);
    expect(find.text('Analyse in 00:10'), findsNothing);

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Analyse fällig'), findsOneWidget);
    expect(find.text('Analyse starten'), findsOneWidget);
  });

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

  testWidgets('warns in settings while the system haptic feedback is off', (
    tester,
  ) async {
    const hint =
        'Das haptische Feedback ist in den Systemeinstellungen des Geräts '
        'ausgeschaltet. Solange es aus ist, vibriert die App nicht.';
    final settings = AppSettings();
    vibrator.systemHapticsEnabled = false;
    await pumpApp(tester, settings: settings);

    await tester.tap(find.text('ERC 2025'));
    await tester.pumpAndSettle();
    expect(find.text(hint), findsOneWidget);

    await tester.tap(find.text('Vibration'));
    await tester.pump();
    expect(find.text(hint), findsNothing);

    await tester.tap(find.text('Vibration'));
    await tester.pump();
    expect(find.text(hint), findsOneWidget);

    vibrator.systemHapticsEnabled = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(hint), findsNothing);
  });

  testWidgets('shows no haptic hint when the platform cannot tell', (
    tester,
  ) async {
    vibrator.systemHapticsEnabled = null;
    await pumpApp(tester);

    await tester.tap(find.text('ERC 2025'));
    await tester.pumpAndSettle();
    expect(find.textContaining('haptische Feedback'), findsNothing);
  });

  testWidgets('opens settings from the Leitlinienprofil chip and applies the '
      'selection to new Reanimationsfälle', (tester) async {
    final settings = AppSettings();
    await pumpApp(tester, settings: settings);

    await tester.tap(find.text('ERC 2025'));
    await tester.pumpAndSettle();

    expect(find.text('Einstellungen'), findsOneWidget);
    expect(find.text('Leitlinienprofil'), findsOneWidget);
    expect(find.text('AHA 2025'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);

    await tester.tap(find.text('AHA 2025'));
    await tester.pump();
    expect(settings.leitlinienprofil, Leitlinienprofil.aha2025);

    final vibrationSwitch = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Vibration'),
    );
    expect(vibrationSwitch.value, isTrue);
    await tester.tap(find.text('Vibration'));
    await tester.pump();
    expect(settings.vibrationEnabled, isFalse);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('AHA 2025'), findsOneWidget);

    await startNow(tester);
    expect(find.text('AHA 2025'), findsNothing);
  });

  testWidgets('shows the AHA pause hint only after ten seconds', (
    tester,
  ) async {
    final settings = AppSettings(leitlinienprofil: Leitlinienprofil.aha2025);
    await pumpApp(tester, settings: settings);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Pulskontrolle über 10 s – CPR fortsetzen'), findsNothing);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.text('Pulskontrolle über 10 s – CPR fortsetzen'),
      findsOneWidget,
    );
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

  group('Zusammenfassung Vorbehandlung', () {
    Finder summaryCard() => find.byType(Card).first;

    String summaryValue(WidgetTester tester, String label) {
      final row = find
          .ancestor(
            of: find.descendant(of: summaryCard(), matching: find.text(label)),
            matching: find.byType(Row),
          )
          .first;
      final texts = find.descendant(of: row, matching: find.byType(Text));
      return tester.widget<Text>(texts.last).data!;
    }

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

    Future<void> enterVorbehandlung(
      WidgetTester tester, {
      int schocks = 0,
      int adrenalin = 0,
      int amiodaron = 0,
    }) async {
      await tester.tap(vorbehandlungButton());
      await tester.pumpAndSettle();
      await tapCount(tester, 'vorbehandlung-schocks-mehr', schocks);
      await tapCount(tester, 'vorbehandlung-adrenalin-mehr', adrenalin);
      await tapCount(tester, 'vorbehandlung-amiodaron-mehr', amiodaron);
      await saveForm(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    Future<void> endCaseWithUebergabe(WidgetTester tester) async {
      await openEndCaseDialog(tester);
      await tester.tap(find.text('Übergabe'));
      await tester.pumpAndSettle();
      expect(find.text('Zusammenfassung'), findsOneWidget);
    }

    testWidgets('shows the totals without a davon part when there is no '
        'Vorbehandlung', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      await recordSchock(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await endCaseWithUebergabe(tester);

      expect(summaryValue(tester, 'Schocks'), '1');
      expect(summaryValue(tester, 'Adrenalin'), '0');
      expect(summaryValue(tester, 'Amiodaron'), '0');
      expect(find.textContaining('davon'), findsNothing);
    });

    testWidgets('breaks out the Vorbehandlung share of Schock, Adrenalin and '
        'Amiodaron totals', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      await enterVorbehandlung(tester, schocks: 3, adrenalin: 1, amiodaron: 2);
      await recordSchock(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await recordSchock(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await endCaseWithUebergabe(tester);

      expect(summaryValue(tester, 'Schocks'), '5 (davon 3 vor Übernahme)');
      expect(summaryValue(tester, 'Adrenalin'), '1 (davon 1 vor Übernahme)');
      expect(summaryValue(tester, 'Amiodaron'), '2 (davon 2 vor Übernahme)');
    });

    testWidgets('hides the Übernahme when it equals the Startzeit', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);
      await endCaseWithUebergabe(tester);

      expect(summaryValue(tester, 'Startzeit'), '08:00:00 Uhr');
      expect(
        find.descendant(of: summaryCard(), matching: find.text('Übernahme')),
        findsNothing,
      );
    });

    testWidgets('shows the Übernahme next to the Startzeit when they differ', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);
      clock.advance(const Duration(seconds: 30));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(vorbehandlungButton());
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, '5 min'));
      await tester.pumpAndSettle();
      await saveForm(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await endCaseWithUebergabe(tester);

      expect(summaryValue(tester, 'Startzeit'), '07:55:00 Uhr');
      expect(summaryValue(tester, 'Übernahme'), '08:00:00 Uhr');
    });

    testWidgets('updates the totals after a Vorbehandlung Korrektur on a '
        'completed case', (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      await enterVorbehandlung(tester, schocks: 2);
      await endCaseWithUebergabe(tester);

      expect(summaryValue(tester, 'Schocks'), '2 (davon 2 vor Übernahme)');

      final vorbehandlungEntry = find.text('Vorbehandlung');
      await tester.scrollUntilVisible(vorbehandlungEntry, 200);
      await tester.pumpAndSettle();
      await tester.tap(vorbehandlungEntry);
      await tester.pumpAndSettle();
      await tapCount(tester, 'vorbehandlung-schocks-mehr');
      await tapCount(tester, 'vorbehandlung-amiodaron-mehr');
      await saveForm(tester);
      await tester.pumpAndSettle();

      expect(summaryValue(tester, 'Schocks'), '3 (davon 3 vor Übernahme)');
      expect(summaryValue(tester, 'Amiodaron'), '1 (davon 1 vor Übernahme)');
      final state = (await store.load()).single;
      expect(
        state.korrekturen.whereType<VorbehandlungKorrigiert>().last.schocks,
        3,
      );
    });
  });

  group('Vorbehandlung', () {
    Future<void> saveLaufzeit(WidgetTester tester, String chip) async {
      expect(find.text('Lief bei Übernahme seit'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, chip));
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
      expect(find.text('08:00:00 Uhr'), findsOneWidget);
      await saveLaufzeit(tester, '5 min');

      expect(find.text('Vorbehandlung gespeichert'), findsOneWidget);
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

      await tester.enterText(
        find.byKey(const ValueKey('vorbehandlung-laufzeit-minuten')),
        '12',
      );
      await tester.pump();
      expect(find.text('Startzeit: 07:48:00 Uhr'), findsOneWidget);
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
      expect(find.text('Lief bei Übernahme seit'), findsOneWidget);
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
  });

  testWidgets('snapshots the Leitlinienprofil per Reanimationsfall', (
    tester,
  ) async {
    final settings = AppSettings();
    await pumpApp(tester, settings: settings);
    await startNow(tester);

    settings.leitlinienprofil = Leitlinienprofil.aha2025;
    await tester.pump();

    expect(find.text('ERC 2025'), findsNothing);
    expect(find.text('AHA 2025'), findsNothing);

    await openEndCaseDialog(tester);
    await tester.tap(find.text('Abbruch'));
    await tester.pumpAndSettle();

    expect(find.text('Zusammenfassung'), findsOneWidget);
    expect(find.textContaining('ERC 2025'), findsOneWidget);

    await tester.tap(
      find
          .descendant(
            of: find.byType(AppBar),
            matching: find.byType(BackButton),
          )
          .hitTestable(),
    );
    await tester.pumpAndSettle();

    expect(find.text('AHA 2025'), findsOneWidget);
    expect(wakeLock.enabled, isFalse);

    await startNow(tester);
    expect(find.text('AHA 2025'), findsNothing);
  });

  testWidgets('keeps the timer accurate after the app is backgrounded', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.advanceWallClockOnly(const Duration(minutes: 3, seconds: 12));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.text('03:12'), findsOneWidget);
    expect(find.text('Analyse fällig'), findsOneWidget);
    expect(find.text('+01:12'), findsOneWidget);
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

  testWidgets('shows the Adrenalin hint after a non-shockable result', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    expect(find.textContaining('Letzte Gabe'), findsNothing);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('Nicht schockbar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asystolie'));
    await tester.pumpAndSettle();

    expect(find.text('Erste Gabe fällig'), findsOneWidget);
    expect(adrenalinGabe, findsOneWidget);
    expect(find.textContaining('Letzte Gabe'), findsNothing);
  });

  testWidgets('shows the Adrenalin hint at the ERC shock count', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('Schockbar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kammerflimmern (VF)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nein'));
    await tester.pumpAndSettle();

    expect(find.text('Erste Gabe fällig'), findsNothing);

    for (var count = 1; count <= 3; count++) {
      await recordSchock(tester);
      expect(find.text('Schocks: $count'), findsOneWidget);
      if (count < 3) {
        expect(find.text('Erste Gabe fällig'), findsNothing);
      }
    }

    expect(find.text('Erste Gabe fällig'), findsOneWidget);
  });

  testWidgets('shows the Adrenalin hint at the AHA shock count', (
    tester,
  ) async {
    await pumpApp(
      tester,
      settings: AppSettings(leitlinienprofil: Leitlinienprofil.aha2025),
    );
    await startNow(tester);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('Schockbar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kammerflimmern (VF)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nein'));
    await tester.pumpAndSettle();

    await recordSchock(tester);
    expect(find.text('Schocks: 1'), findsOneWidget);
    expect(find.text('Erste Gabe fällig'), findsNothing);

    await recordSchock(tester);
    expect(find.text('Schocks: 2'), findsOneWidget);
    expect(find.text('Erste Gabe fällig'), findsOneWidget);
  });

  testWidgets('records an Adrenalin dose and runs the 3-5 minute window', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(adrenalinGabe);
    await tester.pump();

    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 00:00'), findsOneWidget);
    expect(find.text('wartet'), findsOneWidget);
    expect(find.text('03:00'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);

    clock.advance(const Duration(minutes: 3));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fällig'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 03:00'), findsOneWidget);

    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fällig'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 04:00'), findsOneWidget);

    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('fällig'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 05:00'), findsOneWidget);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('überfällig'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 05:01'), findsOneWidget);

    await tester.tap(adrenalinGabe);
    await tester.pump();

    expect(find.text('Letzte Gabe: 08:05 Uhr, vor 00:00'), findsOneWidget);
    expect(find.text('wartet'), findsOneWidget);
  });

  group('Rückgängig nach Ein-Tipp-Erfassung', () {
    testWidgets('undoes an Adrenalin dose', (tester) async {
      await pumpApp(tester);
      await startNow(tester);

      await tester.tap(adrenalinGabe);
      await tester.pump();
      expect(find.text('Erfasst: Adrenalin 1 mg'), findsOneWidget);
      expect(find.text('Letzte Gabe: 08:00 Uhr, vor 00:00'), findsOneWidget);

      await tester.tap(find.text('Rückgängig'));
      await tester.pumpAndSettle();

      expect(find.text('Erfasst: Adrenalin 1 mg'), findsNothing);
      expect(find.textContaining('Letzte Gabe'), findsNothing);
    });

    testWidgets('entering the Analysephase shows no undo notice', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);

      clock.advance(const Duration(minutes: 1));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Analyse starten'));
      await tester.pump();

      expect(find.textContaining('Analysephase ·'), findsOneWidget);
      expect(find.textContaining('Erfasst:'), findsNothing);
      expect(find.text('Rückgängig'), findsNothing);
    });

    testWidgets('keeps an earlier notice when entering the Analysephase', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);

      await tester.tap(adrenalinGabe);
      await tester.pump();
      await tester.tap(find.text('Analyse starten'));
      await tester.pump();

      expect(find.text('Erfasst: Adrenalin 1 mg'), findsOneWidget);
      expect(find.textContaining('Analysephase ·'), findsOneWidget);

      await tester.tap(find.text('Rückgängig'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Letzte Gabe'), findsNothing);
      expect(find.textContaining('Analysephase ·'), findsOneWidget);
    });

    testWidgets('undoes a shockable result together with its Schock', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);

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
      expect(
        find.text(
          'Erfasst: Rhythmusanalyse: Schockbar – Kammerflimmern (VF) · '
          'Schock 1',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Rückgängig'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Analysephase ·'), findsOneWidget);
      expect(find.text('Schockbar'), findsOneWidget);
      expect(find.text('Schocks: 0'), findsOneWidget);
    });

    testWidgets('undoes a ROSC and returns to the Analysephase', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);

      await tester.tap(find.text('Analyse starten'));
      await tester.pump();
      await tester.tap(find.text('ROSC'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ROSC bestätigen'));
      await tester.pumpAndSettle();
      expect(find.text('Erfasst: ROSC'), findsOneWidget);

      await tester.tap(find.text('Rückgängig'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Analysephase ·'), findsOneWidget);
      expect(find.text('Unklar'), findsOneWidget);
    });

    testWidgets('a new entry replaces the notice, and undo targets only it', (
      tester,
    ) async {
      await pumpApp(tester);
      await startNow(tester);

      await tester.tap(adrenalinGabe);
      await tester.pump();
      await recordSchock(tester);

      expect(find.text('Erfasst: Adrenalin 1 mg'), findsNothing);
      expect(find.text('Erfasst: Schock 1'), findsOneWidget);

      await tester.tap(find.text('Rückgängig'));
      await tester.pumpAndSettle();

      expect(find.text('Schocks: 0'), findsOneWidget);
      expect(find.text('Letzte Gabe: 08:00 Uhr, vor 00:00'), findsOneWidget);
    });

    testWidgets('hides the notice after six seconds', (tester) async {
      await pumpApp(tester);
      await startNow(tester);

      await tester.tap(adrenalinGabe);
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Erfasst: Adrenalin 1 mg'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Erfasst: Adrenalin 1 mg'), findsNothing);
      expect(find.text('Rückgängig'), findsNothing);
      expect(find.text('Letzte Gabe: 08:00 Uhr, vor 00:00'), findsOneWidget);
    });
  });

  testWidgets('keeps the Adrenalin window running during the Analysephase', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(adrenalinGabe);
    await tester.pump();
    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 250));

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.textContaining('Analysephase ·'), findsOneWidget);
    expect(find.text('fällig'), findsOneWidget);
  });

  testWidgets('keeps the Adrenalin timer inside a compact landscape phone', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(568, 320);

    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(adrenalinGabe);
    await tester.pump();
    clock.advance(const Duration(minutes: 4));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 04:00'), findsOneWidget);
    expectInsideViewport(
      tester,
      find.text('Letzte Gabe: 08:00 Uhr, vor 04:00'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows Amiodaron with a not-recommended hint before the third '
      'Schock', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    expect(find.text('Amiodaron'), findsOneWidget);
    expect(find.text('nicht empfohlen'), findsOneWidget);
    expect(find.text('erwägen'), findsNothing);
    expect(isButtonEnabled(tester, amiodaronGabe), isFalse);

    for (var count = 0; count < 2; count++) {
      await recordSchock(tester);
    }

    expect(find.text('nicht empfohlen'), findsOneWidget);
    expect(find.text('erwägen'), findsNothing);
    expect(find.textContaining('Letzte Gabe'), findsNothing);

    await recordSchock(tester);

    expect(find.text('nicht empfohlen'), findsNothing);
    expect(find.text('erwägen'), findsOneWidget);
    expect(find.text('300 mg'), findsOneWidget);
    expect(isButtonEnabled(tester, amiodaronGabe), isTrue);
    expect(find.textContaining('Letzte Gabe'), findsNothing);
  });

  testWidgets('records Amiodaron when given and follows the ERC second-dose '
      'trigger', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    for (var count = 0; count < 3; count++) {
      await recordSchock(tester);
    }

    expect(find.text('erwägen'), findsOneWidget);
    expect(find.text('300 mg'), findsOneWidget);
    expect(find.textContaining('Letzte Gabe'), findsNothing);

    await tester.tap(amiodaronGabe);
    await tester.pump();

    expect(find.text('erwägen'), findsNothing);
    expect(find.text('nicht empfohlen'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 00:00'), findsOneWidget);

    await recordSchock(tester);
    expect(find.text('erwägen'), findsNothing);
    expect(find.text('nicht empfohlen'), findsOneWidget);

    clock.advance(const Duration(seconds: 45));
    await tester.pump(const Duration(milliseconds: 250));

    await recordSchock(tester);
    expect(find.text('erwägen'), findsOneWidget);
    expect(find.textContaining('150 mg'), findsOneWidget);

    await tester.tap(amiodaronGabe);
    await tester.pump();

    expect(find.text('erwägen'), findsNothing);
    expect(find.text('nicht empfohlen'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 00:00'), findsOneWidget);
  });

  testWidgets('uses the AHA second Amiodaron dose trigger after the fourth '
      'Schock', (tester) async {
    await pumpApp(
      tester,
      settings: AppSettings(leitlinienprofil: Leitlinienprofil.aha2025),
    );
    await startNow(tester);

    for (var count = 0; count < 3; count++) {
      await recordSchock(tester);
    }
    await tester.tap(amiodaronGabe);
    await tester.pump();
    expect(find.text('erwägen'), findsNothing);
    expect(find.text('nicht empfohlen'), findsOneWidget);

    await recordSchock(tester);

    expect(find.text('erwägen'), findsOneWidget);
    expect(find.textContaining('150 mg'), findsOneWidget);
  });

  testWidgets('keeps the Amiodaron hint inside a compact landscape phone', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(568, 320);

    await pumpApp(tester);
    await startNow(tester);

    expect(find.text('nicht empfohlen'), findsOneWidget);
    expectInsideViewport(tester, find.text('nicht empfohlen'));
    expect(isButtonEnabled(tester, amiodaronGabe), isFalse);

    for (var count = 0; count < 3; count++) {
      await recordSchock(tester);
    }

    expect(find.text('erwägen'), findsOneWidget);
    expect(find.textContaining('300 mg'), findsOneWidget);
    expectInsideViewport(tester, find.text('erwägen'));
    expectInsideViewport(tester, amiodaronGabe);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the timer and primary actions visible on landscape '
      'phones and tablets', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    tester.view.devicePixelRatio = 1;

    for (final size in [
      const Size(568, 320),
      const Size(640, 360),
      const Size(844, 390),
      const Size(1024, 768),
    ]) {
      tester.view.physicalSize = size;
      tester.view.padding = FakeViewPadding(
        top: size.height >= 360 ? 24 : 0,
        bottom: size.height >= 360 ? 24 : 0,
      );
      clock = FakeClock(wallTime: DateTime(2026, 10, 25, 8));
      wakeLock = FakeWakeLock();
      store = InMemoryReanimationsfallStore();

      await pumpApp(tester);

      expect(find.text('Jetzt starten'), findsOneWidget);
      expect(find.byTooltip('Menü öffnen'), findsOneWidget);
      expectInsideViewport(tester, find.text('Jetzt starten'));
      expectInsideViewport(tester, find.byTooltip('Menü öffnen'));
      expect(tester.takeException(), isNull);

      await openDrawer(tester);
      expectInsideViewport(tester, find.widgetWithText(ListTile, 'Über'));
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      await startNow(tester);

      expect(find.text('02:00'), findsOneWidget);
      expect(find.textContaining('Druckphase ·'), findsOneWidget);
      expect(find.text('Schocks: 0'), findsOneWidget);
      expect(find.text('Adrenalin'), findsOneWidget);
      expect(adrenalinGabe, findsOneWidget);
      expect(find.byType(Scrollable), findsNothing);
      expectInsideViewport(tester, find.text('02:00'));
      expectInsideViewport(tester, find.textContaining('Druckphase ·'));
      expectInsideViewport(tester, find.text('Schocks: 0'));
      expectInsideViewport(tester, adrenalinGabe);
      expectInsideViewport(tester, find.byTooltip('Menü öffnen'));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Analyse starten'));
      await tester.pump();

      expect(find.textContaining('Analysephase ·'), findsOneWidget);
      expect(find.text('Schockbar'), findsOneWidget);
      expect(find.text('Nicht schockbar'), findsOneWidget);
      expect(find.text('ROSC'), findsOneWidget);
      expect(find.text('Unklar'), findsOneWidget);
      expect(find.text('Überspringen'), findsNothing);
      expect(find.text('Schocks: 0'), findsOneWidget);
      expectInsideViewport(tester, find.text('Schockbar'));
      expectInsideViewport(tester, find.text('Nicht schockbar'));
      expectInsideViewport(tester, find.text('ROSC'));
      expectInsideViewport(tester, find.text('Unklar'));
      expectInsideViewport(tester, find.text('Schocks: 0'));
      expect(tester.takeException(), isNull, reason: 'size $size');

      await tester.tap(find.text('Schockbar'));
      await tester.pumpAndSettle();
      expect(find.text('Kammerflimmern (VF)'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Schockbar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kammerflimmern (VF)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nein'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Druckphase ·'), findsOneWidget);
      expect(find.text('CPR fortsetzen'), findsNothing);
      expect(tester.takeException(), isNull, reason: 'size $size result');

      await recordSchock(tester);

      expect(find.text('Schocks: 1'), findsOneWidget);
      expect(find.textContaining('Druckphase ·'), findsOneWidget);
      expect(find.text('CPR fortsetzen'), findsNothing);
      expect(tester.takeException(), isNull, reason: 'size $size Schock');

      await leaveRunningCase(tester);
    }
  });

  testWidgets('also fits a portrait phone', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;

    await pumpApp(tester);

    expect(find.text('Jetzt starten'), findsOneWidget);
    expect(find.byTooltip('Menü öffnen'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await startNow(tester);

    expect(find.text('02:00'), findsOneWidget);
    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disables both medication buttons during ROSC', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    for (var count = 0; count < 3; count++) {
      await recordSchock(tester);
    }
    expect(find.text('erwägen'), findsOneWidget);
    expect(isButtonEnabled(tester, adrenalinGabe), isTrue);
    expect(isButtonEnabled(tester, amiodaronGabe), isTrue);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('ROSC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROSC bestätigen'));
    await tester.pumpAndSettle();

    expect(find.text('Reanimation wieder aufnehmen'), findsOneWidget);
    expect(isButtonEnabled(tester, adrenalinGabe), isFalse);
    expect(isButtonEnabled(tester, amiodaronGabe), isFalse);
  });

  testWidgets('emphasizes a due medication card and calms it during ROSC', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    BoxDecoration cardDecoration(String label) =>
        tester
                .widget<Container>(
                  find
                      .ancestor(
                        of: find.text(label),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    // The closest decoration is the badge's, or the card's without one.
    bool hasBadge(String state) =>
        tester
            .widget<DecoratedBox>(
              find
                  .ancestor(
                    of: find.text(state),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration !=
        cardDecoration('Amiodaron');

    final neutral = cardDecoration('Amiodaron');
    expect(neutral.boxShadow, isEmpty);
    expect(hasBadge('nicht empfohlen'), isFalse);

    for (var count = 0; count < 3; count++) {
      await recordSchock(tester);
    }

    final due = cardDecoration('Amiodaron');
    expect(due.color, DueColors.light.dueContainer);
    expect(due.boxShadow!.single.color, DueColors.light.due);
    expect(hasBadge('erwägen'), isTrue);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('ROSC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROSC bestätigen'));
    await tester.pumpAndSettle();

    expect(cardDecoration('Amiodaron').boxShadow, isEmpty);
    expect(cardDecoration('Adrenalin').boxShadow, isEmpty);
  });

  testWidgets('places the medication cards beside the phase on landscape '
      'phones', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;

    for (final size in [const Size(844, 390), const Size(390, 844)]) {
      tester.view.physicalSize = size;
      clock = FakeClock(wallTime: DateTime(2026, 10, 25, 8));
      store = InMemoryReanimationsfallStore();

      await pumpApp(tester);
      await startNow(tester);

      final phase = tester.getRect(find.textContaining('Druckphase ·'));
      final adrenalin = tester.getRect(find.text('Adrenalin'));
      final amiodaron = tester.getRect(find.text('Amiodaron'));
      if (size.width > size.height) {
        expect(adrenalin.left, greaterThan(phase.right), reason: '$size');
        expect(adrenalin.top, lessThan(phase.bottom), reason: '$size');
      } else {
        expect(adrenalin.top, greaterThan(phase.bottom), reason: '$size');
      }
      expect(amiodaron.top, greaterThan(adrenalin.bottom), reason: '$size');
      expectInsideViewport(tester, vorbehandlungButton());
      expectInsideViewport(tester, amiodaronGabe);
      expect(tester.takeException(), isNull, reason: '$size');

      await leaveRunningCase(tester);
    }
  });

  testWidgets('keeps the case open after ROSC and continues the medication '
      'timers', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(adrenalinGabe);
    await tester.pump();

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('ROSC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROSC bestätigen'));
    await tester.pumpAndSettle();

    expect(find.text('ROSC'), findsWidgets);
    expect(find.text('ROSC · Reanimation pausiert'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('Reanimation wieder aufnehmen'), findsOneWidget);
    expect(find.text('Aktionen'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 02:00'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Gabe erfassen').first,
          )
          .onPressed,
      isNull,
    );
    expect(find.text('Zusammenfassung'), findsNothing);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('fällig'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 04:00'), findsOneWidget);
    expect(find.text('Zusammenfassung'), findsNothing);
  });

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

    expect(find.text('Neuer Reanimationsfall'), findsOneWidget);
  });

  testWidgets('restores an active Reanimationsfall after an app restart', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 250));
    await recordSchock(tester);

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));

    await pumpApp(tester);

    expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);
    expect(find.text('Fortsetzen'), findsOneWidget);
    expect(find.text('Jetzt starten'), findsNothing);

    await tester.tap(find.text('Fortsetzen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(find.text('Schocks: 1'), findsOneWidget);
    expect(find.text('00:40'), findsOneWidget);
    expect(wakeLock.enabled, isTrue);
  });

  testWidgets('restores the Analysephase after an app restart', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    clock.advance(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 250));

    await pumpApp(tester);

    expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);
    await tester.tap(find.text('Fortsetzen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('Analysephase ·'), findsOneWidget);
    expect(find.text('00:05'), findsOneWidget);
  });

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

  Future<void> openMesswerte(WidgetTester tester) async {
    await openActions(tester);
    await tester.tap(find.text('Messwerte'));
    await tester.pumpAndSettle();
  }

  Future<void> openMesswertDialog(WidgetTester tester, String typ) async {
    await tester.tap(find.text(typ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> saveMesswert(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Speichern'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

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

  testWidgets('shows Messwerte and notes once in the summary Protokoll', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);
    await openMesswerte(tester);

    await openMesswertDialog(tester, 'Temperatur');
    await tester.enterText(find.byType(TextFormField).at(0), '37,2');
    await saveMesswert(tester);

    await tester.tap(find.text('Notiz erfassen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextFormField), 'Nach der Übergabe');
    await tester.tap(find.text('Speichern'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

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

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übergabe'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Notiz: Nach der Übergabe'), 300);
    expect(find.text('Temperatur: 37,2 °C'), findsOneWidget);
    expect(find.text('Notiz: Nach der Übergabe'), findsOneWidget);
    expect(find.text('Messwerte öffnen'), findsNothing);
    expect(find.text('Messwerte'), findsNothing);
    expect(find.text('Notizen'), findsNothing);
    expect(find.text('37,2 °C'), findsNothing);
    expect(find.text('Nach der Übergabe'), findsNothing);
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

  testWidgets('opens Über from the drawer with the licenses entry', (
    tester,
  ) async {
    await pumpApp(tester);

    await openDrawer(tester);
    expect(find.widgetWithText(ListTile, 'Rechtliches'), findsNothing);
    await selectFromDrawer(tester, 'Über');

    expect(find.text('Über'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AboutPage),
        matching: find.text('HP-CPR'),
      ),
      findsOneWidget,
    );
    expect(find.text('Version 0.1.0 (Build 1)'), findsOneWidget);
    expect(
      find.text('Begleit-App für den High-Performance-CPR-Standard'),
      findsOneWidget,
    );
    expect(find.text('© 2026 Simon Hauck'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('Quellcode und Issues'), findsOneWidget);
    expect(find.text('Lizenzen'), findsOneWidget);
    expect(
      find.text('Lizenztexte der App und ihrer Bibliotheken'),
      findsOneWidget,
    );
  });

  testWidgets('opens the license page with the app and package licenses', (
    tester,
  ) async {
    LicenseRegistry.addLicense(() async* {
      yield const LicenseEntryWithLineBreaks([
        'high_performance_cpr',
      ], 'MIT License\n\nCopyright (c) 2026 Simon Hauck');
      yield const LicenseEntryWithLineBreaks([
        'wakelock_plus',
      ], 'BSD 3-Clause License');
    });

    await pumpApp(tester);

    await openDrawer(tester);
    await selectFromDrawer(tester, 'Über');
    await tester.tap(find.text('Lizenzen'));
    await tester.pumpAndSettle();

    expect(find.text('HP-CPR'), findsOneWidget);
    expect(find.text('0.1.0 (Build 1)'), findsOneWidget);
    expect(find.text('MIT-Lizenz · © 2026 Simon Hauck'), findsOneWidget);
    expect(find.text('high_performance_cpr'), findsOneWidget);
    expect(find.text('wakelock_plus'), findsOneWidget);

    await tester.tap(find.text('high_performance_cpr'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Copyright (c) 2026 Simon Hauck'),
      findsOneWidget,
    );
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

    expect(find.text('Neuer Reanimationsfall'), findsOneWidget);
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

  testWidgets('enables Demo-Modus on the start screen and advances the '
      'simulated case time in 30 second steps', (tester) async {
    final settings = AppSettings();
    await pumpApp(tester, settings: settings);

    expect(find.text('Demo-Modus'), findsOneWidget);
    expect(find.text('Zeit im Fall zum Testen vorspulen.'), findsOneWidget);
    expect(
      tester
          .widget<SwitchListTile>(
            find.widgetWithText(SwitchListTile, 'Demo-Modus'),
          )
          .value,
      isFalse,
    );

    await tester.tap(find.text('Demo-Modus'));
    await tester.pump();
    expect(settings.demoMode, isTrue);

    await startNow(tester);

    expect(find.text('+30 s'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('+30 s'));
      await tester.pump();
    }

    expect(find.text('Analyse fällig'), findsOneWidget);
    expect(find.text('+00:00'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);
  });

  testWidgets('advances the Adrenalin Zeitfenster with the demo action', (
    tester,
  ) async {
    await pumpApp(tester, settings: AppSettings(demoMode: true));
    await startNow(tester);

    await tester.tap(adrenalinGabe);
    await tester.pump();
    expect(find.text('wartet'), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      await tester.tap(find.text('+30 s'));
      await tester.pump();
    }

    expect(find.text('fällig'), findsOneWidget);
  });

  testWidgets('advances the Analysephase pause with the demo action', (
    tester,
  ) async {
    await pumpApp(tester, settings: AppSettings(demoMode: true));
    await startNow(tester);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    expect(find.text('+30 s'), findsOneWidget);

    await tester.tap(find.text('+30 s'));
    await tester.pump();

    expect(find.text('Pause über 5 s – CPR fortsetzen'), findsOneWidget);
  });

  testWidgets('restores a demo case with its simulated time and action', (
    tester,
  ) async {
    await pumpApp(tester, settings: AppSettings(demoMode: true));
    await startNow(tester);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('+30 s'));
      await tester.pump();
    }
    expect(find.text('01:00'), findsNWidgets(2));

    await pumpApp(tester);

    expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);
    await tester.tap(find.text('Fortsetzen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('+30 s'), findsOneWidget);
    expect(find.text('01:00'), findsNWidgets(2));
  });

  testWidgets('marks a demo case in the summary and the Einsatzlog', (
    tester,
  ) async {
    await pumpApp(tester, settings: AppSettings(demoMode: true));
    await startNow(tester);

    await tester.tap(find.text('+30 s'));
    await tester.pump();
    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbruch'));
    await tester.pumpAndSettle();

    expect(find.text('Zusammenfassung'), findsOneWidget);
    expect(find.text('Demo'), findsOneWidget);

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
    expect(find.text('CPR 00:30 · ERC 2025 · Demo'), findsOneWidget);
  });

  testWidgets('hides the Demo-Modus toggle while an active case is shown', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    await leaveRunningCase(tester);

    expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);
    expect(find.text('Demo-Modus'), findsNothing);
  });

  testWidgets('does not persist the Demo-Modus toggle across an app restart', (
    tester,
  ) async {
    final settings = AppSettings();
    await pumpApp(tester, settings: settings);

    await tester.tap(find.text('Demo-Modus'));
    await tester.pump();
    expect(settings.demoMode, isTrue);

    await pumpApp(tester);

    expect(
      tester
          .widget<SwitchListTile>(
            find.widgetWithText(SwitchListTile, 'Demo-Modus'),
          )
          .value,
      isFalse,
    );
  });

  testWidgets('keeps the demo action inside a compact landscape phone', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(568, 320);

    await pumpApp(tester, settings: AppSettings(demoMode: true));

    expectInsideViewport(
      tester,
      find.widgetWithText(SwitchListTile, 'Demo-Modus'),
    );
    expect(find.text('Zeit im Fall zum Testen vorspulen.'), findsNothing);
    expect(tester.takeException(), isNull);

    await startNow(tester);

    expect(find.text('+30 s'), findsOneWidget);
    expectInsideViewport(tester, find.text('+30 s'));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    expect(find.text('+30 s'), findsOneWidget);
    expectInsideViewport(tester, find.text('+30 s'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('edits, removes, and restores a live Schock from the Protokoll', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);
    await recordSchock(tester);
    clock.advance(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 250));

    await openActions(tester);
    await tester.tap(find.text('Protokoll'));
    await tester.pumpAndSettle();

    expect(find.text('Reanimationsfall gestartet'), findsOneWidget);
    expect(find.text('Schock 1'), findsOneWidget);
    expect(
      find.text(
        'Im laufenden Fall sind nur Startzeit, Übernahme, Schocks, Medikamente, Messwerte und Notizen korrigierbar.',
      ),
      findsNothing,
    );
    expect(find.text('Messwert erfassen'), findsNothing);

    await tester.tap(find.text('Schock 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bearbeiten'));
    await tester.pumpAndSettle();

    expect(find.text('Schock bearbeiten'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '0');
    await tester.enterText(fields.at(1), '05');
    await tester.enterText(fields.at(2), '150');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(find.text('Schock 1 · 150 J'), findsOneWidget);
    expect(find.text('00:05'), findsOneWidget);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    expect(find.text('Schocks: 1'), findsOneWidget);

    await openActions(tester);
    await tester.tap(find.text('Protokoll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schock 1 · 150 J'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entfernen'));
    await tester.pumpAndSettle();

    expect(find.text('Eintrag entfernt'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Schock 1 · 150 J'), findsNothing);

    await tester.tap(find.text('Änderungsverlauf'));
    await tester.pumpAndSettle();
    expect(find.text('Schock'), findsOneWidget);
    expect(find.text('Schock · 150 J'), findsOneWidget);
    final entferntRow = find
        .ancestor(of: find.text('Entfernt'), matching: find.byType(InkWell))
        .first;
    await tester.tap(
      find.descendant(of: entferntRow, matching: find.text('Schock · 150 J')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wiederherstellen'));
    await tester.pumpAndSettle();

    expect(find.text('Eintrag wiederhergestellt'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Schock 1 · 150 J'), findsOneWidget);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    expect(find.text('Schocks: 1'), findsOneWidget);
  });

  testWidgets(
    'offers edit and remove for structural entries in the live Protokoll',
    (tester) async {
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

      await openActions(tester);
      await tester.tap(find.text('Protokoll'));
      await tester.pumpAndSettle();

      final rhythmusanalyse = find.text(
        'Rhythmusanalyse: Schockbar – Kammerflimmern (VF)',
      );
      expect(rhythmusanalyse, findsOneWidget);
      await tester.tap(rhythmusanalyse);
      await tester.pumpAndSettle();
      expect(find.text('Bearbeiten'), findsOneWidget);
      expect(find.text('Entfernen'), findsOneWidget);
    },
  );

  testWidgets('edits and restores a completed Protokoll entry', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1000);
    await pumpApp(tester);
    await startNow(tester);
    await recordSchock(tester);
    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));

    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übergabe'));
    await tester.pumpAndSettle();

    expect(find.text('Schock 1'), findsOneWidget);
    await tester.tap(find.text('Schock 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entfernen'));
    await tester.pumpAndSettle();

    expect(find.text('Schock 1'), findsNothing);
    final schocksRow = find
        .ancestor(of: find.text('Schocks'), matching: find.byType(Row))
        .first;
    expect(
      find.descendant(of: schocksRow, matching: find.text('0')),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('Änderungsverlauf'));
    await tester.pumpAndSettle();
    expect(find.text('Schock'), findsOneWidget);
    await tester.tap(find.text('Schock'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wiederherstellen'));
    await tester.pumpAndSettle();

    expect(find.text('Schock 1'), findsOneWidget);
    expect(
      find.descendant(of: schocksRow, matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('rebuilds CPR duration after a completed ROSC removal and '
      'refreshes the Einsatzlog', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1000);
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
    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Reanimation wieder aufnehmen'));
    await tester.pump();
    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 250));
    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übergabe'));
    await tester.pumpAndSettle();

    final cprRow = find
        .ancestor(
          of: find.text('CPR-Dauer (ohne ROSC)'),
          matching: find.byType(Row),
        )
        .first;
    expect(
      find.descendant(of: cprRow, matching: find.text('03:00')),
      findsOneWidget,
    );

    await tester.tap(find.text('ROSC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entfernen'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: cprRow, matching: find.text('04:00')),
      findsOneWidget,
    );

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    await openDrawer(tester);
    await selectFromDrawer(tester, 'Einsatzlog');

    expect(find.text('CPR 04:00 · ERC 2025'), findsOneWidget);
  });

  testWidgets('corrects a live Adrenalin dose and time from the Protokoll', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);
    await tester.tap(adrenalinGabe);
    await tester.pump();
    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 250));

    await openActions(tester);
    await tester.tap(find.text('Protokoll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adrenalin 1 mg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bearbeiten'));
    await tester.pumpAndSettle();

    expect(find.text('Dosis korrigieren'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '1');
    await tester.enterText(fields.at(1), '00');
    await tester.enterText(fields.at(2), '2');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(find.text('Adrenalin 2 mg'), findsOneWidget);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    expect(find.text('Letzte Gabe: 08:01 Uhr, vor 00:00'), findsOneWidget);
  });

  testWidgets('validates a corrected Protokoll time against the case bounds', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);
    await recordSchock(tester);
    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));

    await openActions(tester);
    await tester.tap(find.text('Protokoll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schock 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bearbeiten'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '5');
    await tester.enterText(fields.at(1), '00');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(
      find.text('Bitte einen Zeitpunkt innerhalb des Falls eingeben.'),
      findsOneWidget,
    );
    expect(find.text('Schock bearbeiten'), findsOneWidget);
  });

  testWidgets('corrects a Notiz from the live Protokoll', (tester) async {
    await pumpApp(tester);
    await startNow(tester);
    await tester.tap(find.text('Aktionen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notiz'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Erste Notiz');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));

    await openActions(tester);
    await tester.tap(find.text('Protokoll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notiz: Erste Notiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bearbeiten'));
    await tester.pumpAndSettle();

    expect(find.text('Notiz bearbeiten'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '0');
    await tester.enterText(fields.at(1), '05');
    await tester.enterText(fields.at(2), 'Korrigierte Notiz');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(find.text('Notiz: Korrigierte Notiz'), findsOneWidget);
    expect(find.text('00:05'), findsOneWidget);
  });

  testWidgets('corrects a completed Rhythmusanalyse result', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1000);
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
    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übergabe'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.text('Rhythmusanalyse: Schockbar – Kammerflimmern (VF)'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bearbeiten'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Schockbar – Pulslose Kammertachykardie (pVT)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Rhythmusanalyse: Schockbar – Pulslose Kammertachykardie (pVT)',
      ),
      findsOneWidget,
    );
  });

  testWidgets('fits the Protokoll into a compact landscape phone', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(568, 320);

    await pumpApp(tester);
    await startNow(tester);
    await recordSchock(tester);
    await openActions(tester);
    await tester.ensureVisible(find.text('Protokoll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Protokoll'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Im laufenden Fall sind nur Startzeit, Übernahme, Schocks, Medikamente, Messwerte und Notizen korrigierbar.',
      ),
      findsNothing,
    );
    expect(find.text('Schock 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the Protokoll from the ROSC actions', (tester) async {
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
    await tester.tap(find.text('Protokoll'));
    await tester.pumpAndSettle();

    expect(find.text('Reanimationsfall gestartet'), findsOneWidget);
    expect(find.text('ROSC'), findsOneWidget);
    expect(
      find.text(
        'Im laufenden Fall sind nur Startzeit, Übernahme, Schocks, Medikamente, Messwerte und Notizen korrigierbar.',
      ),
      findsNothing,
    );
  });

  testWidgets(
    'edits, removes, and restores a live Messwert from the Protokoll',
    (tester) async {
      await pumpApp(tester);
      await startNow(tester);
      clock.advance(const Duration(seconds: 10));
      await tester.pump(const Duration(milliseconds: 250));
      await openMesswerte(tester);
      await openMesswertDialog(tester, 'Temperatur');
      await tester.enterText(find.byType(TextFormField).at(0), '36,5');
      await tester.enterText(find.byType(TextFormField).at(1), 'rektal');
      await saveMesswert(tester);

      await tester.tap(find.byType(BackButton).first);
      await tester.pumpAndSettle();
      await openActions(tester);
      await tester.tap(find.text('Protokoll'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Temperatur: 36,5 °C'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bearbeiten'));
      await tester.pumpAndSettle();

      expect(find.text('Messwert bearbeiten'), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '0');
      await tester.enterText(fields.at(1), '05');
      await tester.enterText(fields.at(2), '37,2');
      await tester.enterText(fields.at(3), 'oral');
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      expect(find.text('Temperatur: 37,2 °C'), findsOneWidget);
      expect(find.text('oral'), findsOneWidget);

      await tester.tap(find.text('Temperatur: 37,2 °C'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entfernen'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Temperatur: 37,2 °C'), findsNothing);

      await tester.tap(find.text('Änderungsverlauf'));
      await tester.pumpAndSettle();
      final entferntRow = find
          .ancestor(of: find.text('Entfernt'), matching: find.byType(InkWell))
          .first;
      await tester.tap(
        find.descendant(
          of: entferntRow,
          matching: find.text('Temperatur: 37,2 °C'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wiederherstellen'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));

      expect(find.text('Temperatur: 37,2 °C'), findsOneWidget);
    },
  );

  testWidgets('refreshes summary Messwerte and Notizen after a correction', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);
    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    await openMesswerte(tester);
    await openMesswertDialog(tester, 'Temperatur');
    await tester.enterText(find.byType(TextFormField).at(0), '36,5');
    await saveMesswert(tester);
    await tester.tap(find.text('Notiz erfassen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextFormField), 'Patient kalt');
    await tester.tap(find.text('Speichern'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    await openEndCaseDialog(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übergabe'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Temperatur: 36,5 °C'), 300);
    expect(find.text('Temperatur: 36,5 °C'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Notiz: Patient kalt'), 300);
    await tester.ensureVisible(find.text('Notiz: Patient kalt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notiz: Patient kalt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entfernen'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('Notiz: Patient kalt'), findsNothing);

    await tester.scrollUntilVisible(find.text('Temperatur: 36,5 °C'), -300);
    await tester.tap(find.text('Temperatur: 36,5 °C'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entfernen'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('Temperatur: 36,5 °C'), findsNothing);
  });

  testWidgets('fits the Protokoll into a portrait phone', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);

    await pumpApp(tester);
    await startNow(tester);
    await recordSchock(tester);
    await openActions(tester);
    await tester.tap(find.text('Protokoll'));
    await tester.pumpAndSettle();

    expect(find.text('Schock 1'), findsOneWidget);
    expect(
      find.text(
        'Im laufenden Fall sind nur Startzeit, Übernahme, Schocks, Medikamente, Messwerte und Notizen korrigierbar.',
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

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

    expect(find.text('Aktiver Reanimationsfall'), findsOneWidget);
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

  testWidgets('vibrates once when the compression timer runs out and not again '
      'on rebuild or resume', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(seconds: 119));
    await tester.pump(const Duration(milliseconds: 250));
    expect(vibrator.calls, 0);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 250));
    expect(vibrator.calls, 1);

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 250));

    expect(vibrator.calls, 1);
  });

  testWidgets('does not vibrate when a case opens already due', (tester) async {
    await pumpApp(tester);
    await startNow(tester);
    clock.advance(const Duration(minutes: 3));
    await pumpApp(tester);
    await tester.tap(find.text('Fortsetzen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(vibrator.calls, 0);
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
