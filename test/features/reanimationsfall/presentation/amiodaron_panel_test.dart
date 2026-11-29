import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';

import '../../../support/app_harness.dart';
import '../../../support/medikament_finders.dart';

void main() {
  setUpAppHarness();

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
}
