import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';
import 'package:high_performance_cpr/features/installation/presentation/install_dialogs.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';

import '../../../support/fake_app_installer.dart';

void main() {
  Future<void> pumpAndRun(WidgetTester tester, AppInstaller installer) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => runInstall(context, installer),
            child: const Text('install'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('install'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the native prompt without a dialog of its own', (
    tester,
  ) async {
    final installer = FakeAppInstaller(InstallAction.nativePrompt);
    await pumpAndRun(tester, installer);

    expect(installer.promptCount, 1);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('explains the manual steps for Chromium without a prompt', (
    tester,
  ) async {
    final installer = FakeAppInstaller(InstallAction.chromiumSteps);
    await pumpAndRun(tester, installer);

    expect(installer.promptCount, 0);
    expect(find.text('App installieren'), findsOneWidget);
    expect(find.textContaining('Am Computer'), findsOneWidget);
    expect(find.textContaining('Auf Android'), findsOneWidget);

    await tester.tap(find.text('Schließen'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('explains the share-sheet steps on iOS', (tester) async {
    await pumpAndRun(tester, FakeAppInstaller(InstallAction.iosSteps));

    expect(find.text('Zum Home-Bildschirm hinzufügen'), findsOneWidget);
    expect(find.textContaining('Teilen-Menü'), findsOneWidget);
    expect(find.textContaining('„Zum Home-Bildschirm“'), findsOneWidget);
  });

  testWidgets('does nothing when there is nothing to install', (tester) async {
    final installer = FakeAppInstaller();
    await pumpAndRun(tester, installer);

    expect(installer.promptCount, 0);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
