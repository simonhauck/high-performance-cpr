import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/adrenalin.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/rhythmusanalyse.dart';

import '../../../support/fake_clock.dart';

void main() {
  group('Analysephase', () {
    test('pauses the compression timer and starts the pause counter', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 45));
      reanimationsfall.enterAnalysephase();

      final paused = reanimationsfall.snapshot();
      expect(paused.phase, Reanimationsphase.analysephase);
      expect(paused.compressionRemaining, const Duration(seconds: 75));
      expect(paused.pauseDuration, Duration.zero);
      expect(paused.isPauseOverdue, isFalse);

      clock.advance(const Duration(seconds: 30));
      final later = reanimationsfall.snapshot();

      expect(later.compressionRemaining, const Duration(seconds: 75));
      expect(later.pauseDuration, const Duration(seconds: 30));
    });

    test('uses the Leitlinienprofil-specific pause target', () {
      for (final (profil, target) in [
        (Leitlinienprofil.erc2025, const Duration(seconds: 5)),
        (Leitlinienprofil.aha2025, const Duration(seconds: 10)),
      ]) {
        final clock = FakeClock();
        final reanimationsfall = Reanimationsfall.start(
          clock: clock,
          leitlinienprofil: profil,
        );
        reanimationsfall.enterAnalysephase();

        clock.advance(target);
        final atTarget = reanimationsfall.snapshot();
        expect(atTarget.isPauseOverdue, isFalse, reason: '$profil');

        clock.advance(const Duration(seconds: 1));
        final overdue = reanimationsfall.snapshot();
        expect(overdue.isPauseOverdue, isTrue, reason: '$profil');
        expect(
          overdue.pauseDuration,
          target + const Duration(seconds: 1),
          reason: '$profil',
        );
      }
    });

    test('rejects entering the Analysephase twice', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      reanimationsfall.enterAnalysephase();

      expect(reanimationsfall.enterAnalysephase, throwsStateError);
    });

    test('completeRhythmusanalyse records a shockable result without a shock '
        'and starts a fresh two-minute Druckphase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 45));
      reanimationsfall.enterAnalysephase();
      clock.advance(const Duration(seconds: 5));
      reanimationsfall.completeRhythmusanalyse(
        RhythmusanalyseErgebnis.kammerflimmern,
      );

      final resumed = reanimationsfall.snapshot();
      expect(resumed.phase, Reanimationsphase.druckphase);
      expect(resumed.compressionRemaining, const Duration(minutes: 2));
      expect(resumed.pauseDuration, Duration.zero);
      expect(resumed.rhythmusanalyseEintraege, hasLength(1));
      expect(
        resumed.rhythmusanalyseEintraege.single.ergebnis,
        RhythmusanalyseErgebnis.kammerflimmern,
      );
      expect(
        resumed.rhythmusanalyseEintraege.single.zeitpunkt,
        const Duration(seconds: 50),
      );
      expect(resumed.schockAnzahl, 0);

      clock.advance(const Duration(seconds: 10));
      expect(
        reanimationsfall.snapshot().compressionRemaining,
        const Duration(minutes: 1, seconds: 50),
      );
    });

    test('completeRhythmusanalyse records the result before the shock and '
        'starts a fresh two-minute Druckphase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 30));
      reanimationsfall.enterAnalysephase();
      clock.advance(const Duration(seconds: 5));
      reanimationsfall.completeRhythmusanalyse(
        RhythmusanalyseErgebnis.pulsloseKammertachykardie,
        schockAbgegeben: true,
      );

      final resumed = reanimationsfall.snapshot();
      expect(resumed.phase, Reanimationsphase.druckphase);
      expect(resumed.compressionRemaining, const Duration(minutes: 2));
      expect(resumed.schockAnzahl, 1);
      expect(resumed.schocks.single.zeitpunkt, const Duration(seconds: 35));
      expect(resumed.schocks.single.energieJoule, isNull);
      expect(
        resumed.rhythmusanalyseEintraege.single.zeitpunkt,
        const Duration(seconds: 35),
      );
    });

    test('completeRhythmusanalyse records a non-shockable result and makes '
        'the first Adrenalin dose due', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      reanimationsfall.enterAnalysephase();
      reanimationsfall.completeRhythmusanalyse(
        RhythmusanalyseErgebnis.asystolie,
      );

      final snapshot = reanimationsfall.snapshot();
      expect(snapshot.phase, Reanimationsphase.druckphase);
      expect(snapshot.istErsteAdrenalinGabeFaellig, isTrue);
      expect(
        snapshot.adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.keine,
      );
      expect(snapshot.adrenalinGaben, isEmpty);
      expect(snapshot.letzteAdrenalinGabe, isNull);
    });

    test(
      'completeRhythmusanalyse records Unklar without a note and resumes',
      () {
        final clock = FakeClock();
        final reanimationsfall = Reanimationsfall.start(clock: clock);

        reanimationsfall.enterAnalysephase();
        reanimationsfall.completeRhythmusanalyse(
          RhythmusanalyseErgebnis.unklar,
        );

        final snapshot = reanimationsfall.snapshot();
        expect(snapshot.phase, Reanimationsphase.druckphase);
        expect(
          snapshot.rhythmusanalyseEintraege.single.ergebnis,
          RhythmusanalyseErgebnis.unklar,
        );
      },
    );

    test(
      'completeRhythmusanalyse rejects a shock for a non-shockable result',
      () {
        final clock = FakeClock();
        final reanimationsfall = Reanimationsfall.start(clock: clock);
        reanimationsfall.enterAnalysephase();

        expect(
          () => reanimationsfall.completeRhythmusanalyse(
            RhythmusanalyseErgebnis.asystolie,
            schockAbgegeben: true,
          ),
          throwsArgumentError,
        );
        expect(
          reanimationsfall.snapshot().phase,
          Reanimationsphase.analysephase,
        );
        expect(reanimationsfall.snapshot().rhythmusanalyseEintraege, isEmpty);
      },
    );

    test('completeRhythmusanalyse rejects a shock for Unklar', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);
      reanimationsfall.enterAnalysephase();

      expect(
        () => reanimationsfall.completeRhythmusanalyse(
          RhythmusanalyseErgebnis.unklar,
          schockAbgegeben: true,
        ),
        throwsArgumentError,
      );
    });

    test('completeRhythmusanalyse requires the Analysephase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      expect(
        () => reanimationsfall.completeRhythmusanalyse(
          RhythmusanalyseErgebnis.kammerflimmern,
        ),
        throwsStateError,
      );
    });

    test('completeRhythmusanalyse rejects a second result in the same '
        'Analysephase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);
      reanimationsfall.enterAnalysephase();
      reanimationsfall.completeRhythmusanalyse(
        RhythmusanalyseErgebnis.kammerflimmern,
      );

      expect(
        () => reanimationsfall.completeRhythmusanalyse(
          RhythmusanalyseErgebnis.asystolie,
        ),
        throwsStateError,
      );
      expect(
        reanimationsfall.snapshot().rhythmusanalyseEintraege,
        hasLength(1),
      );
    });

    test('skipping records the skip without a reason and starts a fresh '
        'two-minute Druckphase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(minutes: 2, seconds: 15));
      reanimationsfall.enterAnalysephase();
      clock.advance(const Duration(seconds: 8));
      reanimationsfall.skipRhythmusanalyse();

      final skipped = reanimationsfall.snapshot();
      expect(skipped.phase, Reanimationsphase.druckphase);
      expect(skipped.compressionRemaining, const Duration(minutes: 2));
      final skip = skipped.letzteRhythmusanalyseUeberspringung;
      expect(skip, isNotNull);
      expect(skip!.zeitpunkt, const Duration(minutes: 2, seconds: 23));
      expect(skipped.pauseDuration, Duration.zero);
    });

    test('keeps every skipped Rhythmusanalyse', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      reanimationsfall.enterAnalysephase();
      reanimationsfall.skipRhythmusanalyse();
      clock.advance(const Duration(minutes: 2));
      reanimationsfall.enterAnalysephase();
      reanimationsfall.skipRhythmusanalyse();

      final skipped = reanimationsfall.snapshot();
      expect(skipped.uebersprungeneRhythmusanalysen, hasLength(2));
    });

    test('skipping requires the Analysephase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      expect(reanimationsfall.skipRhythmusanalyse, throwsStateError);
    });

    test('recovers suspended time while the Analysephase is paused', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);
      reanimationsfall.enterAnalysephase();

      clock.advanceWallClockOnly(const Duration(seconds: 12));
      reanimationsfall.reconcileWithWallClock();

      final paused = reanimationsfall.snapshot();
      expect(paused.phase, Reanimationsphase.analysephase);
      expect(paused.pauseDuration, const Duration(seconds: 12));
      expect(paused.isPauseOverdue, isTrue);
      expect(paused.compressionRemaining, const Duration(minutes: 2));
    });
  });
}
