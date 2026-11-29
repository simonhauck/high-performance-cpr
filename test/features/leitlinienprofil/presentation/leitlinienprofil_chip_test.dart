import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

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
}
