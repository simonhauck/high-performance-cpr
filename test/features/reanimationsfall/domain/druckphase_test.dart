import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/adrenalin.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/amiodaron.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';

import '../../../support/fake_clock.dart';

void main() {
  group('Druckphase', () {
    test('starts at two minutes with the first compression as Startzeit', () {
      final clock = FakeClock(wallTime: DateTime(2026, 10, 25, 8, 30));
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      final snapshot = reanimationsfall.snapshot();

      expect(snapshot.startzeit, DateTime(2026, 10, 25, 8, 30));
      expect(snapshot.reanimationsdauer, Duration.zero);
      expect(snapshot.phase, Reanimationsphase.druckphase);
      expect(snapshot.compressionRemaining, const Duration(minutes: 2));
      expect(snapshot.isRhythmusanalyseDue, isFalse);
      expect(snapshot.leitlinienprofil, Leitlinienprofil.erc2025);
    });

    test('counts the compression cycle down while the Druckphase runs', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 30));

      final snapshot = reanimationsfall.snapshot();
      expect(snapshot.reanimationsdauer, const Duration(seconds: 30));
      expect(snapshot.compressionRemaining, const Duration(seconds: 90));
      expect(snapshot.isRhythmusanalyseDue, isFalse);
    });

    test(
      'makes the Rhythmusanalyse due at 0:00 and counts overdue time up',
      () {
        final clock = FakeClock();
        final reanimationsfall = Reanimationsfall.start(clock: clock);

        clock.advance(const Duration(minutes: 2));
        final due = reanimationsfall.snapshot();

        expect(due.isRhythmusanalyseDue, isTrue);
        expect(due.phase, Reanimationsphase.druckphase);
        expect(due.compressionRemaining, Duration.zero);
        expect(due.rhythmusanalyseOverdue, Duration.zero);

        clock.advance(const Duration(seconds: 5));
        final overdue = reanimationsfall.snapshot();

        expect(overdue.isRhythmusanalyseDue, isTrue);
        expect(
          overdue.reanimationsdauer,
          const Duration(minutes: 2, seconds: 5),
        );
        expect(overdue.rhythmusanalyseOverdue, const Duration(seconds: 5));
      },
    );

    test('snapshots the vibration setting per Reanimationsfall', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(
        clock: clock,
        vibrationEnabled: false,
      );

      final snapshot = reanimationsfall.snapshot();
      expect(snapshot.vibrationEnabled, isFalse);
    });
  });

  group('DruckphaseNeustart', () {
    test('resets only the compression cycle and records an event', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      reanimationsfall.recordAdrenalin();
      reanimationsfall.recordSchock();
      reanimationsfall.recordSchock();
      reanimationsfall.recordSchock();
      clock.advance(const Duration(seconds: 90));
      reanimationsfall.restartDruckphase();

      final restarted = reanimationsfall.snapshot();
      expect(restarted.phase, Reanimationsphase.druckphase);
      expect(restarted.kannDruckphaseNeuStarten, isTrue);
      expect(restarted.compressionRemaining, const Duration(minutes: 2));
      expect(restarted.druckphaseNeustarts, hasLength(1));
      expect(
        restarted.druckphaseNeustarts.single.zeitpunkt,
        const Duration(seconds: 90),
      );
      expect(restarted.cprDauer, const Duration(seconds: 90));
      expect(restarted.adrenalinSeitLetzterGabe, const Duration(seconds: 90));
      expect(
        restarted.adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.wartet,
      );
      expect(restarted.amiodaronHinweis, AmiodaronHinweis.ersteGabe);

      clock.advance(const Duration(seconds: 10));
      expect(
        reanimationsfall.snapshot().compressionRemaining,
        const Duration(minutes: 1, seconds: 50),
      );
    });

    test('requires the Druckphase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);
      expect(reanimationsfall.snapshot().kannDruckphaseNeuStarten, isTrue);

      reanimationsfall.enterAnalysephase();
      expect(reanimationsfall.snapshot().kannDruckphaseNeuStarten, isFalse);
      expect(reanimationsfall.restartDruckphase, throwsStateError);
    });

    test('requires the running case', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);
      reanimationsfall.recordRosc();

      expect(reanimationsfall.snapshot().kannDruckphaseNeuStarten, isFalse);
      expect(reanimationsfall.restartDruckphase, throwsStateError);
    });
  });
}
