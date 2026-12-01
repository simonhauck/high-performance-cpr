import 'package:flutter_test/flutter_test.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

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

    expect(find.text('Aktiver Reanimationsfall'), findsNWidgets(2));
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

    expect(find.text('Aktiver Reanimationsfall'), findsNWidgets(2));
    await tester.tap(find.text('Fortsetzen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('Analysephase ·'), findsOneWidget);
    expect(find.text('00:05'), findsOneWidget);
  });
}
