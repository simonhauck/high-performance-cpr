import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/reanimationsfall/domain/amiodaron.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/rhythmusanalyse.dart';

import '../../../support/fake_clock.dart';

void main() {
  group('ROSC', () {
    test('records ROSC from the Analysephase and ends the segment', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 10));
      reanimationsfall.enterAnalysephase();
      clock.advance(const Duration(seconds: 5));
      reanimationsfall.completeRhythmusanalyse(RhythmusanalyseErgebnis.rosc);

      final rosc = reanimationsfall.snapshot();
      expect(rosc.zustand, ReanimationsfallZustand.rosc);
      expect(rosc.istRosc, isTrue);
      expect(rosc.abschnitte.single.ende, const Duration(seconds: 15));
      expect(
        rosc.rhythmusanalyseEintraege.single.ergebnis,
        RhythmusanalyseErgebnis.rosc,
      );
      expect(rosc.compressionRemaining, Duration.zero);
    });

    test('rejects a shock with ROSC', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);
      reanimationsfall.enterAnalysephase();

      expect(
        () => reanimationsfall.completeRhythmusanalyse(
          RhythmusanalyseErgebnis.rosc,
          schockAbgegeben: true,
        ),
        throwsArgumentError,
      );
      expect(reanimationsfall.snapshot().istLaufend, isTrue);
    });

    test('records ROSC directly and stops the arrest timers', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);
      reanimationsfall.recordAdrenalin();

      clock.advance(const Duration(seconds: 60));
      reanimationsfall.recordRosc();

      final rosc = reanimationsfall.snapshot();
      expect(rosc.zustand, ReanimationsfallZustand.rosc);
      expect(rosc.abschnitte.single.ende, const Duration(seconds: 60));
      expect(rosc.cprDauer, const Duration(seconds: 60));
      expect(rosc.roscEreignisse.single.zeitpunkt, const Duration(seconds: 60));
      expect(rosc.isRhythmusanalyseDue, isFalse);
      expect(rosc.isPauseOverdue, isFalse);
      expect(rosc.amiodaronHinweis, AmiodaronHinweis.keine);

      expect(reanimationsfall.recordSchock, throwsStateError);
      expect(reanimationsfall.enterAnalysephase, throwsStateError);
      expect(reanimationsfall.recordAdrenalin, throwsStateError);
      expect(reanimationsfall.recordRosc, throwsStateError);

      clock.advance(const Duration(minutes: 1));
      final later = reanimationsfall.snapshot();
      expect(later.reanimationsdauer, const Duration(minutes: 2));
      expect(later.cprDauer, const Duration(seconds: 60));
      expect(later.adrenalinSeitLetzterGabe, const Duration(seconds: 60));
      expect(later.letzteAdrenalinGabe, isNotNull);
    });

    test('a Reanimationswiederbeginn starts a new segment and a fresh '
        'Druckphase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 60));
      reanimationsfall.recordRosc();
      clock.advance(const Duration(seconds: 30));
      reanimationsfall.resumeResuscitation();

      final resumed = reanimationsfall.snapshot();
      expect(resumed.zustand, ReanimationsfallZustand.laufend);
      expect(resumed.phase, Reanimationsphase.druckphase);
      expect(resumed.compressionRemaining, const Duration(minutes: 2));
      expect(resumed.cprDauer, const Duration(seconds: 60));
      expect(resumed.abschnitte, hasLength(2));
      expect(resumed.abschnitte.last.start, const Duration(seconds: 90));
      expect(resumed.abschnitte.last.ende, isNull);
      expect(
        resumed.wiederbeginnEreignisse.single.zeitpunkt,
        const Duration(seconds: 90),
      );

      clock.advance(const Duration(seconds: 10));
      final running = reanimationsfall.snapshot();
      expect(running.cprDauer, const Duration(seconds: 70));
      expect(running.compressionRemaining, const Duration(seconds: 110));
      expect(reanimationsfall.resumeResuscitation, throwsStateError);
    });
  });
}
