import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/rhythmusanalyse.dart';

import '../../../support/fake_clock.dart';

void main() {
  group('Schock', () {
    test('a manual Schock in the Druckphase records the event without pausing '
        'the compression timer', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 30));
      reanimationsfall.recordSchock();

      final running = reanimationsfall.snapshot();
      expect(running.phase, Reanimationsphase.druckphase);
      expect(running.schockAnzahl, 1);
      expect(running.schocks.single.zeitpunkt, const Duration(seconds: 30));
      expect(running.schocks.single.energieJoule, isNull);
      expect(running.compressionRemaining, const Duration(seconds: 90));

      clock.advance(const Duration(seconds: 10));
      expect(
        reanimationsfall.snapshot().compressionRemaining,
        const Duration(seconds: 80),
      );
      expect(reanimationsfall.snapshot().isRhythmusanalyseDue, isFalse);
    });

    test('a manual Schock after the due time keeps the overdue analysis', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(minutes: 2, seconds: 5));
      reanimationsfall.recordSchock();

      final running = reanimationsfall.snapshot();
      expect(running.isRhythmusanalyseDue, isTrue);
      expect(running.rhythmusanalyseOverdue, const Duration(seconds: 5));
      expect(running.compressionRemaining, Duration.zero);

      clock.advance(const Duration(seconds: 10));
      expect(
        reanimationsfall.snapshot().rhythmusanalyseOverdue,
        const Duration(seconds: 15),
      );
    });

    test(
      'a manual Schock in the Analysephase keeps the result requirement',
      () {
        final clock = FakeClock();
        final reanimationsfall = Reanimationsfall.start(clock: clock);

        clock.advance(const Duration(seconds: 45));
        reanimationsfall.enterAnalysephase();
        clock.advance(const Duration(seconds: 5));
        reanimationsfall.recordSchock();

        final recorded = reanimationsfall.snapshot();
        expect(recorded.phase, Reanimationsphase.analysephase);
        expect(recorded.schockAnzahl, 1);
        expect(recorded.pauseDuration, const Duration(seconds: 5));
        expect(recorded.rhythmusanalyseEintraege, isEmpty);

        reanimationsfall.completeRhythmusanalyse(
          RhythmusanalyseErgebnis.kammerflimmern,
        );
        expect(reanimationsfall.snapshot().phase, Reanimationsphase.druckphase);
      },
    );

    test('records an optional energy on the Schock event', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      reanimationsfall.recordSchock(energieJoule: 200);

      expect(reanimationsfall.snapshot().schocks.single.energieJoule, 200);
      expect(
        () => reanimationsfall.recordSchock(energieJoule: 0),
        throwsArgumentError,
      );
    });

    test('rejects a Schock after ROSC', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);
      reanimationsfall.recordRosc();

      expect(reanimationsfall.recordSchock, throwsStateError);
    });
  });
}
