import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:high_performance_cpr/ui/theme/due_colors.dart';

import '../../../support/app_harness.dart';
import '../../../support/medikament_finders.dart';

void main() {
  setUpAppHarness();

  testWidgets('disables both medication buttons during ROSC', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    for (var count = 0; count < 3; count++) {
      await recordSchock(tester);
    }
    expect(find.text('erwägen'), findsOneWidget);
    expect(isButtonEnabled(tester, adrenalinGabe), isTrue);
    expect(isButtonEnabled(tester, amiodaronGabe), isTrue);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('ROSC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROSC bestätigen'));
    await tester.pumpAndSettle();

    expect(find.text('Reanimation wieder aufnehmen'), findsOneWidget);
    expect(isButtonEnabled(tester, adrenalinGabe), isFalse);
    expect(isButtonEnabled(tester, amiodaronGabe), isFalse);
  });

  testWidgets('emphasizes a due medication card and calms it during ROSC', (
    tester,
  ) async {
    await pumpApp(tester);
    await startNow(tester);

    BoxDecoration cardDecoration(String label) =>
        tester
                .widget<Container>(
                  find
                      .ancestor(
                        of: find.text(label),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    // The closest decoration is the badge's, or the card's without one.
    bool hasBadge(String state) =>
        tester
            .widget<DecoratedBox>(
              find
                  .ancestor(
                    of: find.text(state),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration !=
        cardDecoration('Amiodaron');

    final neutral = cardDecoration('Amiodaron');
    expect(neutral.boxShadow, isEmpty);
    expect(hasBadge('nicht empfohlen'), isFalse);

    for (var count = 0; count < 3; count++) {
      await recordSchock(tester);
    }

    final due = cardDecoration('Amiodaron');
    expect(due.color, DueColors.light.dueContainer);
    expect(due.boxShadow!.single.color, DueColors.light.due);
    expect(hasBadge('erwägen'), isTrue);

    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('ROSC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROSC bestätigen'));
    await tester.pumpAndSettle();

    expect(cardDecoration('Amiodaron').boxShadow, isEmpty);
    expect(cardDecoration('Adrenalin').boxShadow, isEmpty);
  });

  testWidgets('keeps the case open after ROSC and continues the medication '
      'timers', (tester) async {
    await pumpApp(tester);
    await startNow(tester);

    await tester.tap(adrenalinGabe);
    await tester.pump();

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Analyse starten'));
    await tester.pump();
    await tester.tap(find.text('ROSC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ROSC bestätigen'));
    await tester.pumpAndSettle();

    expect(find.text('ROSC'), findsWidgets);
    expect(find.text('ROSC · Reanimation pausiert'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('Reanimation wieder aufnehmen'), findsOneWidget);
    expect(find.text('Aktionen'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 02:00'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Gabe erfassen').first,
          )
          .onPressed,
      isNull,
    );
    expect(find.text('Zusammenfassung'), findsNothing);

    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('fällig'), findsOneWidget);
    expect(find.text('Letzte Gabe: 08:00 Uhr, vor 04:00'), findsOneWidget);
    expect(find.text('Zusammenfassung'), findsNothing);
  });
}
