import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';

import '../../../support/app_harness.dart';
import '../../../support/medikament_finders.dart';

void main() {
  setUpAppHarness();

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
}
