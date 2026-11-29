import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/about/presentation/about_page.dart';

import '../../../support/app_harness.dart';

void main() {
  setUpAppHarness();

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
}
