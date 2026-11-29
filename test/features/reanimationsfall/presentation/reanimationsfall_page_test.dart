import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/ui/theme/due_colors.dart';

import '../../../support/app_harness.dart';
import '../../../support/medikament_finders.dart';

void main() {
  setUpAppHarness();

  testWidgets('shows the phase strip, the shock count, and Weitere Aktionen', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    expect(
      find.text('Druckphase · Jetzt 2 Minuten komprimieren'),
      findsOneWidget,
    );
    expect(find.text('Schocks: 0'), findsOneWidget);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Druckphase · Analyse jetzt starten'), findsOneWidget);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    expect(find.text('Analysephase · Jetzt Rhythmus prüfen'), findsOneWidget);
    expect(find.text('Schockbar'), findsOneWidget);
    expect(find.text('Nicht schockbar'), findsOneWidget);
    expect(find.text('ROSC'), findsOneWidget);
    expect(find.text('Unklar'), findsOneWidget);
    expect(find.text('Überspringen'), findsNothing);
    expect(find.byIcon(Icons.bolt), findsNWidgets(2));
    expect(find.byIcon(Icons.flash_off), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.question_mark), findsOneWidget);
    expect(find.text('Aktionen'), findsOneWidget);
    expect(find.text('Schock (0)'), findsNothing);

    await openActions(tester);
    expect(find.text('Weitere Aktionen'), findsOneWidget);
    expect(find.text('Erfassen'), findsOneWidget);
    expect(find.text('Ansehen'), findsOneWidget);
    expect(find.text('Messwerte'), findsOneWidget);
    expect(find.text('Notiz'), findsOneWidget);
    expect(find.text('Schock erfassen'), findsOneWidget);
    final erfassenTop = tester.getTopLeft(find.text('Erfassen')).dy;
    final messwerteTop = tester.getTopLeft(find.text('Messwerte')).dy;
    final ansehenTop = tester.getTopLeft(find.text('Ansehen')).dy;
    expect(messwerteTop, greaterThan(erfassenTop));
    expect(messwerteTop, lessThan(ansehenTop));
    expect(find.text('Druckphase neu starten'), findsNothing);
    expect(find.text('Letzten Schock korrigieren'), findsNothing);
    expect(find.text('Letzten Schock rückgängig'), findsNothing);
  });

  testWidgets('counts the Druckphase down and the Reanimationsdauer up', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('01:30'), findsOneWidget);
    expect(find.text('00:30'), findsOneWidget);
  });

  testWidgets('shows Analyse fällig at 0:00 and counts the overdue time up', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Analyse fällig'), findsOneWidget);
    expect(find.text('+00:00'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);

    clock.advance(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Analyse fällig'), findsOneWidget);
    expect(find.text('+00:05'), findsOneWidget);
    expect(find.text('02:05'), findsOneWidget);
  });

  testWidgets('uses the due color for due states and error only for overdue', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    Color? badgeColorOf(String text) {
      final badge = tester.widget<DecoratedBox>(
        find
            .ancestor(of: find.text(text), matching: find.byType(DecoratedBox))
            .first,
      );
      return (badge.decoration as BoxDecoration).color;
    }

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    expect(colorOf('Analyse fällig'), DueColors.light.onDueContainer);

    await tester.tap(adrenalinGabe);
    await tester.pump();
    clock.advance(const Duration(minutes: 3));
    await tester.pump(const Duration(milliseconds: 250));
    expect(badgeColorOf('fällig'), DueColors.light.due);
    expect(colorOf('fällig'), DueColors.light.onDue);

    clock.advance(const Duration(minutes: 2, seconds: 1));
    await tester.pump(const Duration(milliseconds: 250));
    final scheme = Theme.of(tester.element(find.text('überfällig')))
        .colorScheme;
    expect(badgeColorOf('überfällig'), scheme.error);
    expect(colorOf('überfällig'), scheme.onError);
    expect(scheme.primary, isNot(scheme.error));
  });

  testWidgets('keeps the manual Analyse starten action available before it is'
      'due', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    expect(find.text('Analyse starten'), findsOneWidget);

    clock.advance(const Duration(minutes: 1, seconds: 50));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Analyse starten'), findsOneWidget);
    expect(find.text('Analyse in 00:10'), findsNothing);

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Analyse fällig'), findsOneWidget);
    expect(find.text('Analyse starten'), findsOneWidget);
  });

  testWidgets('shows the AHA pause hint only after ten seconds', (
    tester,
  ) async {
    final settings = AppSettings(leitlinienprofil: Leitlinienprofil.aha2025);
    await pumpApp(tester, settings: settings);
    await startNow(tester);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Pulskontrolle über 10 s – CPR fortsetzen'), findsNothing);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.text('Pulskontrolle über 10 s – CPR fortsetzen'),
      findsOneWidget,
    );
  });

  testWidgets('keeps the timer accurate after the app is backgrounded', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.advanceWallClockOnly(const Duration(minutes: 3, seconds: 12));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.text('03:12'), findsOneWidget);
    expect(find.text('Analyse fällig'), findsOneWidget);
    expect(find.text('+01:12'), findsOneWidget);
  });

  testWidgets('vibrates once when the compression timer runs out and not again '
      'on rebuild or resume', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    clock.advance(const Duration(seconds: 119));
    await tester.pump(const Duration(milliseconds: 250));
    expect(vibrator.calls, 0);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 250));
    expect(vibrator.calls, 1);

    clock.advance(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 250));

    expect(vibrator.calls, 1);
  });

  testWidgets('does not vibrate when a case opens already due', (tester) async {
    await pumpApp(tester);
    await startNow(tester);
    clock.advance(const Duration(minutes: 3));
    await pumpApp(tester);
    await tester.tap(find.text('Fortsetzen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Druckphase ·'), findsOneWidget);
    expect(vibrator.calls, 0);
  });
}
