import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';

import '../../support/app_harness.dart';
import '../../support/fake_app_installer.dart';

void main() {
  setUpAppHarness();

  Finder installEntry() => find.descendant(
    of: find.byType(Drawer),
    matching: find.text('App installieren'),
  );

  testWidgets('shows no install entry where the app cannot be installed', (
    tester,
  ) async {
    await pumpApp(tester, appInstaller: FakeAppInstaller());
    await openDrawer(tester);

    expect(installEntry(), findsNothing);
  });

  testWidgets('triggers the native prompt from the install entry', (
    tester,
  ) async {
    final installer = FakeAppInstaller(InstallAction.nativePrompt);
    await pumpApp(tester, appInstaller: installer);
    await openDrawer(tester);

    await selectFromDrawer(tester, 'App installieren');

    expect(installer.promptCount, 1);
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('opens the share-sheet steps on iOS', (tester) async {
    await pumpApp(
      tester,
      appInstaller: FakeAppInstaller(InstallAction.iosSteps),
    );
    await openDrawer(tester);

    await selectFromDrawer(tester, 'App installieren');

    expect(find.text('Zum Home-Bildschirm hinzufügen'), findsOneWidget);
  });

  testWidgets('keeps the install entry while a Reanimationsfall runs', (
    tester,
  ) async {
    final installer = FakeAppInstaller(InstallAction.chromiumSteps);
    await pumpApp(tester, appInstaller: installer);
    await startNow(tester);
    await openDrawer(tester);

    expect(installEntry(), findsOneWidget);
  });

  testWidgets('drops the install entry once the app is installed', (
    tester,
  ) async {
    final installer = FakeAppInstaller(InstallAction.nativePrompt);
    await pumpApp(tester, appInstaller: installer);
    await openDrawer(tester);
    expect(installEntry(), findsOneWidget);

    installer.action = InstallAction.none;
    await tester.pump();

    expect(installEntry(), findsNothing);
  });
}
