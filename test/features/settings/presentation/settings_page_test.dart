import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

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
}
