import 'package:flutter_test/flutter_test.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

  const hint = 'Dieses Gerät oder dieser Browser unterstützt keine Vibration.';

  testWidgets('hints that vibration is unsupported while the switch is on', (
    tester,
  ) async {
    vibrator.supported = false;
    await pumpApp(tester);

    await tester.tap(find.text('ERC 2025'));
    await tester.pumpAndSettle();
    expect(find.text(hint), findsOneWidget);

    await tester.tap(find.text('Vibration'));
    await tester.pump();
    expect(find.text(hint), findsNothing);

    await tester.tap(find.text('Vibration'));
    await tester.pump();
    expect(find.text(hint), findsOneWidget);
  });

  testWidgets('shows no hint when vibration is supported', (tester) async {
    vibrator.supported = true;
    await pumpApp(tester);

    await tester.tap(find.text('ERC 2025'));
    await tester.pumpAndSettle();
    expect(find.text(hint), findsNothing);
  });
}
