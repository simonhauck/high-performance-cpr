import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';

import '../../../support/fake_clock.dart';

void main() {
  group('Timing', () {
    test('keeps the Reanimationsdauer accurate when the wall clock jumps', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 45));
      clock.advanceWallClockOnly(const Duration(hours: 1));

      expect(
        reanimationsfall.snapshot().reanimationsdauer,
        const Duration(seconds: 45),
      );
      expect(
        reanimationsfall.snapshot().compressionRemaining,
        const Duration(seconds: 75),
      );
    });

    test('recovers suspended time when the monotonic clock stopped', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advanceWallClockOnly(const Duration(minutes: 3));
      reanimationsfall.reconcileWithWallClock();

      final snapshot = reanimationsfall.snapshot();
      expect(snapshot.reanimationsdauer, const Duration(minutes: 3));
      expect(snapshot.isRhythmusanalyseDue, isTrue);
      expect(snapshot.rhythmusanalyseOverdue, const Duration(minutes: 1));
    });

    test('never shortens the Reanimationsdauer when the wall clock jumps '
        'backwards', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 45));
      clock.advanceWallClockOnly(const Duration(hours: -1));
      reanimationsfall.reconcileWithWallClock();

      expect(
        reanimationsfall.snapshot().reanimationsdauer,
        const Duration(seconds: 45),
      );
    });
  });
}
