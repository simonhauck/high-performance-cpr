import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:high_performance_cpr/app.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_store.dart';
import 'package:high_performance_cpr/features/settings/data/disclaimer_store.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/features/tutorial/data/tutorial_store.dart';
import 'package:high_performance_cpr/features/tutorial/presentation/tutorial_page.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';

import 'support/fake_clock.dart';
import 'support/medikament_finders.dart';
import 'support/fake_wake_lock.dart';
import 'support/roboto_font.dart';

void main() {
  setUpAll(loadRobotoFont);

  testWidgets('fits the start page and running case at 360x640', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);

    final clock = FakeClock(wallTime: DateTime(2026, 10, 25, 8));
    PackageInfo.setMockInitialValues(
      appName: 'HP-CPR',
      packageName: 'io.github.simonhauck.highperformancecpr',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );

    await tester.pumpWidget(
      HpCprApp(
        key: UniqueKey(),
        clock: clock,
        wakeLock: FakeWakeLock(),
        store: InMemoryReanimationsfallStore(),
        disclaimerStore: InMemoryDisclaimerStore(),
        tutorialStore: InMemoryTutorialStore(seen: true),
      ),
    );
    await tester.pumpAndSettle();

    expectNoScale(tester, find.text('Neuer Reanimationsfall'));
    expectInsideViewport(tester, find.text('ERC 2025'));
    expectInsideViewport(tester, find.byTooltip('Menü öffnen'));

    final startButton = find.text('Jetzt starten');
    await tester.ensureVisible(startButton);
    await tester.pumpAndSettle();
    await tester.tap(startButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expectNoScale(tester, find.textContaining('Druckphase ·'));
    expectNoScale(tester, find.text('02:00'));
    expectInsideViewport(tester, find.text('Schocks: 0'));
    final vorbehandlung = find.text('Vorbehandlung erfassen');
    expect(vorbehandlung, findsOneWidget);
    expectNoScale(tester, vorbehandlung);
    expectInsideViewport(tester, vorbehandlung);
    expectInsideViewport(tester, find.text('Aktionen'));
    expect(
      tester.getRect(vorbehandlung).right,
      lessThan(tester.getRect(find.text('Aktionen')).left),
    );
    expectInsideViewport(tester, adrenalinGabe);

    final amiodaronNotRecommended = find.text('nicht empfohlen');
    expect(amiodaronNotRecommended, findsOneWidget);
    expectInsideViewport(tester, amiodaronNotRecommended);
    expect(isButtonEnabled(tester, amiodaronGabe), isFalse);

    final phaseLabel = find.text('Druckphase · Jetzt 2 Minuten komprimieren');
    expect(phaseLabel, findsOneWidget);
    expect(
      tester.renderObject<RenderParagraph>(phaseLabel).didExceedMaxLines,
      isFalse,
    );

    await tester.tap(adrenalinGabe);
    await tester.pump();
    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 250));

    final lastDose = find.text('Letzte Gabe: 08:00 Uhr, vor 01:00');
    expect(lastDose, findsOneWidget);
    expectNoScale(tester, lastDose);
    expectInsideViewport(tester, lastDose);

    for (var i = 0; i < 3; i++) {
      await recordSchock(tester);
    }

    final amiodaronTitle = find.text('Amiodaron');
    final amiodaronState = find.text('erwägen');
    final amiodaronDose = find.text('300 mg');
    final amiodaronGive = amiodaronGabe;
    expect(amiodaronTitle, findsOneWidget);
    expect(amiodaronState, findsOneWidget);
    expect(amiodaronDose, findsOneWidget);
    expect(amiodaronGive, findsOneWidget);
    expectNoScale(tester, amiodaronTitle);
    expectNoScale(tester, amiodaronState);
    expectNoScale(tester, amiodaronDose);
    expectNoScale(tester, amiodaronGive);
    expectInsideViewport(tester, amiodaronTitle);
    expectInsideViewport(tester, amiodaronState);
    expectInsideViewport(tester, amiodaronDose);
    expectInsideViewport(tester, amiodaronGive);

    await tester.tap(amiodaronGive);
    await tester.pumpAndSettle();

    expect(find.text('erwägen'), findsNothing);
    expect(find.text('nicht empfohlen'), findsOneWidget);
    final amiodaronLastDose = find.text('Letzte Gabe: 08:00 Uhr, vor 01:00');
    expect(amiodaronLastDose, findsOneWidget);
    expectNoScale(tester, amiodaronLastDose);
    expectInsideViewport(tester, amiodaronLastDose);
    expect(tester.takeException(), isNull);
  }, skip: kIsWeb);

  testWidgets('wraps the Vorbehandlung button instead of shrinking it in '
      'Demo-Modus at 360x640', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    PackageInfo.setMockInitialValues(
      appName: 'HP-CPR',
      packageName: 'io.github.simonhauck.highperformancecpr',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );

    await tester.pumpWidget(
      HpCprApp(
        key: UniqueKey(),
        clock: FakeClock(wallTime: DateTime(2026, 10, 25, 8)),
        wakeLock: FakeWakeLock(),
        settings: AppSettings(demoMode: true),
        store: InMemoryReanimationsfallStore(),
        tutorialStore: InMemoryTutorialStore(seen: true),
      ),
    );
    await tester.pumpAndSettle();
    final startButton = find.text('Jetzt starten');
    await tester.ensureVisible(startButton);
    await tester.pumpAndSettle();
    await tester.tap(startButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final vorbehandlung = find.text('Vorbehandlung erfassen');
    expect(vorbehandlung, findsOneWidget);
    expectNoScale(tester, vorbehandlung);
    expectNoScale(tester, find.text('+30 s'));
    expectInsideViewport(tester, vorbehandlung);
    expect(
      tester.renderObject<RenderParagraph>(vorbehandlung).didExceedMaxLines,
      isFalse,
    );
    expect(
      tester.getRect(vorbehandlung).right,
      lessThan(tester.getRect(find.text('Aktionen')).left),
    );
    expect(tester.takeException(), isNull);
  }, skip: kIsWeb);

  testWidgets('keeps the Rhythmusanalyse choice labels at full size at '
      '360x640', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    PackageInfo.setMockInitialValues(
      appName: 'HP-CPR',
      packageName: 'io.github.simonhauck.highperformancecpr',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );

    final clock = FakeClock(wallTime: DateTime(2026, 10, 25, 8));
    await tester.pumpWidget(
      HpCprApp(
        key: UniqueKey(),
        clock: clock,
        wakeLock: FakeWakeLock(),
        store: InMemoryReanimationsfallStore(),
        disclaimerStore: InMemoryDisclaimerStore(),
        tutorialStore: InMemoryTutorialStore(seen: true),
      ),
    );
    await tester.pumpAndSettle();
    final startButton = find.text('Jetzt starten');
    await tester.ensureVisible(startButton);
    await tester.pumpAndSettle();
    await tester.tap(startButton);
    await tester.pump();

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    for (final label in ['Schockbar', 'Nicht schockbar', 'ROSC', 'Unklar']) {
      final choice = find.text(label);
      expect(choice, findsOneWidget);
      expectNoScale(tester, choice);
      expectInsideViewport(tester, choice);
      expect(
        tester.renderObject<RenderParagraph>(choice).didExceedMaxLines,
        isFalse,
      );
    }
    expect(tester.takeException(), isNull);
  }, skip: kIsWeb);

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    testWidgets('renders every tutorial page without overflow at '
        '${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const TutorialPage(canStartDemo: true),
        ),
      );
      await tester.pumpAndSettle();

      while (find.text('Weiter').evaluate().isNotEmpty) {
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Weiter'));
        await tester.pumpAndSettle();
      }

      expectInsideViewport(tester, find.text('Demo-Fall starten'));
      expectInsideViewport(tester, find.text('Später'));
      expect(tester.takeException(), isNull);
    }, skip: kIsWeb);
  }
}

Future<void> recordSchock(WidgetTester tester) async {
  await tester.tap(find.text('Aktionen'));
  await tester.pumpAndSettle();

  final schock = find.text('Schock erfassen');
  await tester.ensureVisible(schock);
  await tester.pumpAndSettle();
  await tester.tap(schock);
  await tester.pumpAndSettle();
}

void expectNoScale(WidgetTester tester, Finder finder) {
  final localSize = tester.getSize(finder);
  final rect = tester.getRect(finder);

  expect(
    rect.width,
    closeTo(localSize.width, 0.5),
    reason: '$finder is horizontally scaled down',
  );
  expect(
    rect.height,
    closeTo(localSize.height, 0.5),
    reason: '$finder is vertically scaled down',
  );
}

void expectInsideViewport(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  final padding = tester.view.padding;
  final top = padding.top / tester.view.devicePixelRatio;
  final bottom = size.height - padding.bottom / tester.view.devicePixelRatio;

  expect(rect.left, greaterThanOrEqualTo(0));
  expect(rect.top, greaterThanOrEqualTo(top));
  expect(rect.right, lessThanOrEqualTo(size.width));
  expect(rect.bottom, lessThanOrEqualTo(bottom));
}
