import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:high_performance_cpr/app.dart';
import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_store.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/phase_action_bar.dart';
import 'package:high_performance_cpr/features/settings/data/disclaimer_store.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/features/tutorial/data/tutorial_store.dart';
import 'package:high_performance_cpr/features/update/domain/app_updater.dart';

import 'fake_app_installer.dart';
import 'fake_app_updater.dart';
import 'fake_clock.dart';
import 'fake_vibrator.dart';
import 'fake_wake_lock.dart';
import 'roboto_font.dart';

// The fakes are recreated in the setUp of `setUpAppHarness`, so no state is
// shared between tests. Every test file runs in its own isolate.
late FakeClock clock;
late FakeWakeLock wakeLock;
late FakeVibrator vibrator;
late InMemoryReanimationsfallStore store;

/// Mocks the app info the About page reads.
void mockPackageInfo() {
  PackageInfo.setMockInitialValues(
    appName: 'HP-CPR',
    packageName: 'io.github.simonhauck.highperformancecpr',
    version: '0.1.0',
    buildNumber: '1',
    buildSignature: '',
  );
}

/// Loads the Roboto font once and gives every test fresh fakes and an empty
/// in-memory store. Call it at the top of `main` in tests that use [pumpApp].
void setUpAppHarness() {
  setUpAll(loadRobotoFont);

  setUp(() {
    clock = FakeClock(wallTime: DateTime(2026, 10, 25, 8));
    wakeLock = FakeWakeLock();
    vibrator = FakeVibrator();
    store = InMemoryReanimationsfallStore();
    mockPackageInfo();
  });
}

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
  AppInstaller? appInstaller,
  AppUpdater? appUpdater,
  bool showFirstStartDialogs = true,
}) async {
  await tester.pumpWidget(
    HpCprApp(
      appInstaller: appInstaller ?? FakeAppInstaller(),
      appUpdater: appUpdater ?? FakeAppUpdater(),
      showFirstStartDialogs: showFirstStartDialogs,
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

/// Sends the app to the background and brings it back.
Future<void> resumeApp(WidgetTester tester) async {
  const states = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];
  for (final state in states) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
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

/// Answers „Ja“ on the first step of the open Vorbehandlung form.
Future<void> answerVorbehandlungJa(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('vorbehandlung-ja')));
  await tester.pumpAndSettle();
}

/// Moves the open Vorbehandlung form to its counts step.
Future<void> goToVorbehandlungAnzahlen(WidgetTester tester) async {
  await answerVorbehandlungJa(tester);
  await tester.tap(find.text('Weiter'));
  await tester.pumpAndSettle();
}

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
