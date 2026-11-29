import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_store.dart';

import '../../../support/app_harness.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_wake_lock.dart';
import '../../../support/medikament_finders.dart';

void main() {
  setUpAppHarness();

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
}
