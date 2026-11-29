import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';

import '../../../support/fake_clock.dart';

void main() {
  group('Case lifecycle', () {
    test('ends the Reanimationsfall with a reason and freezes the timers', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 60));
      reanimationsfall.recordRosc();
      clock.advance(const Duration(seconds: 30));
      reanimationsfall.endReanimationsfall(Beendigungsgrund.uebergabe);

      final ended = reanimationsfall.snapshot();
      expect(ended.zustand, ReanimationsfallZustand.beendet);
      expect(ended.istBeendet, isTrue);
      expect(ended.ende!.grund, Beendigungsgrund.uebergabe);
      expect(ended.ende!.zeitpunkt, const Duration(seconds: 90));
      expect(ended.reanimationsdauer, const Duration(seconds: 90));
      expect(ended.cprDauer, const Duration(seconds: 60));
      expect(ended.abschnitte.single.ende, const Duration(seconds: 60));

      expect(reanimationsfall.recordSchock, throwsStateError);
      expect(reanimationsfall.resumeResuscitation, throwsStateError);
      expect(
        () => reanimationsfall.endReanimationsfall(Beendigungsgrund.abbruch),
        throwsStateError,
      );
    });

    test('ends the Reanimationsfall from the running Druckphase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 30));
      reanimationsfall.endReanimationsfall(Beendigungsgrund.abbruch);

      final ended = reanimationsfall.snapshot();
      expect(ended.ende!.grund, Beendigungsgrund.abbruch);
      expect(ended.abschnitte.single.ende, const Duration(seconds: 30));
      expect(ended.cprDauer, const Duration(seconds: 30));
    });

    test('marks a case as Verworfen and keeps it open for documentation', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 30));
      reanimationsfall.recordSchock();
      reanimationsfall.discardReanimationsfall();

      final discarded = reanimationsfall.snapshot();
      expect(discarded.istVerworfen, isTrue);
      expect(discarded.verworfenAm, const Duration(seconds: 30));
      expect(discarded.schockAnzahl, 1);
      expect(() => reanimationsfall.recordSchock(), throwsStateError);
    });
  });
}
