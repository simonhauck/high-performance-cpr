import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/about/presentation/about_page.dart';
import 'package:high_performance_cpr/features/impressum/presentation/impressum_page.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_session.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_store.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/features/tutorial/data/tutorial_store.dart';
import 'package:high_performance_cpr/features/tutorial/presentation/demo_start_request.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/navigation/app_routes.dart';

import '../../../support/app_harness.dart' show mockPackageInfo;
import '../../../support/disk_asset_bundle.dart';
import '../../../support/fake_app_installer.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_vibrator.dart';
import '../../../support/roboto_font.dart';

void main() {
  // The tests serve the bundled files from disk, which the web test runner
  // cannot read.
  group('Impressum page', () {
    setUpAll(loadRobotoFont);

    late AppRoutes routes;

    setUp(() {
      final clock = FakeClock(wallTime: DateTime(2026, 10, 25, 8));
      routes = AppRoutes(
        settings: AppSettings(),
        clock: clock,
        vibrator: FakeVibrator(),
        session: ReanimationsfallSession(
          store: InMemoryReanimationsfallStore(),
          clock: clock,
        ),
        tutorialStore: InMemoryTutorialStore(seen: true),
        demoStartRequest: DemoStartRequest(),
        appInstaller: FakeAppInstaller(),
      );
      mockPackageInfo();
    });

    Future<void> pump(WidgetTester tester, Widget home) {
      return tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: DefaultAssetBundle(bundle: DiskAssetBundle(), child: home),
        ),
      );
    }

    testWidgets('opens from the About page and shows the contact data', (
      tester,
    ) async {
      await pump(tester, AboutPage(routes: routes));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Impressum'));
      await tester.pumpAndSettle();

      expect(find.byType(ImpressumPage), findsOneWidget);
      expect(find.text('Angaben gemäß § 5 DDG'), findsOneWidget);
      expect(find.text('Simon Hauck'), findsOneWidget);
      expect(find.text('Marktstraße 3B'), findsOneWidget);
      expect(find.text('25451 Quickborn'), findsOneWidget);
      expect(find.text('Telefon: 017664479035'), findsOneWidget);
      expect(find.text('E-Mail: hp-cpr@simonhauck.de'), findsOneWidget);
    });
  }, skip: kIsWeb);
}
