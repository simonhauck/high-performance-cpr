import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';

import '../../../support/fake_clock.dart';

void main() {
  group('Nicht abgeschlossen', () {
    test('ends at the last Protokolleintrag, not at the current time', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 40));
      fall.recordSchock();
      clock.advance(const Duration(hours: 5));
      fall.endReanimationsfallNichtAbgeschlossen();

      final snapshot = fall.snapshot();
      expect(snapshot.zustand, ReanimationsfallZustand.beendet);
      expect(snapshot.ende!.grund, Beendigungsgrund.nichtAbgeschlossen);
      expect(snapshot.ende!.zeitpunkt, const Duration(seconds: 40));
      expect(snapshot.reanimationsdauer, const Duration(seconds: 40));
      expect(snapshot.cprDauer, const Duration(seconds: 40));
      expect(snapshot.abschnitte.single.ende, const Duration(seconds: 40));
      expect(fall.recordSchock, throwsStateError);
      expect(fall.endReanimationsfallNichtAbgeschlossen, throwsStateError);
    });

    test('endReanimationsfall with the reason uses the last entry too', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 10));
      fall.recordSchock();
      clock.advance(const Duration(hours: 1));
      fall.endReanimationsfall(Beendigungsgrund.nichtAbgeschlossen);

      expect(fall.snapshot().ende!.zeitpunkt, const Duration(seconds: 10));
    });

    test('ends a case without entries at its Übernahme', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(hours: 3));
      fall.endReanimationsfallNichtAbgeschlossen();

      expect(fall.snapshot().ende!.zeitpunkt, Duration.zero);
      expect(fall.snapshot().reanimationsdauer, Duration.zero);
    });

    test('ignores a removed entry when looking for the last one', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 20));
      fall.recordSchock();
      clock.advance(const Duration(seconds: 30));
      final last = fall.recordSchock();
      clock.advance(const Duration(hours: 3));
      fall.applyProtokollKorrektur(ProtokollEintragEntfernt(ziel: last));
      fall.endReanimationsfallNichtAbgeschlossen();

      expect(fall.snapshot().ende!.zeitpunkt, const Duration(seconds: 20));
    });

    test('uses the corrected time of an entry', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 60));
      final schock = fall.recordSchock();
      clock.advance(const Duration(seconds: 60));
      fall.applyProtokollKorrektur(
        SchockKorrigiert(ziel: schock, zeitpunkt: const Duration(seconds: 45)),
      );
      fall.endReanimationsfallNichtAbgeschlossen();

      expect(fall.snapshot().ende!.zeitpunkt, const Duration(seconds: 45));
    });

    test('ends a case in ROSC at the ROSC entry', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 90));
      fall.recordRosc();
      clock.advance(const Duration(hours: 4));
      fall.endReanimationsfallNichtAbgeschlossen();

      final snapshot = fall.snapshot();
      expect(snapshot.ende!.zeitpunkt, const Duration(seconds: 90));
      expect(snapshot.reanimationsdauer, const Duration(seconds: 90));
      expect(snapshot.cprDauer, const Duration(seconds: 90));
    });

    test('measures the Reanimationsdauer from a corrected Startzeit', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);

      fall.correctVorbehandlung(
        uebernahme: clock.now(),
        laufzeitBeiUebernahme: const Duration(minutes: 5),
      );
      clock.advance(const Duration(seconds: 30));
      fall.recordSchock();
      clock.advance(const Duration(hours: 3));
      fall.endReanimationsfallNichtAbgeschlossen();

      expect(
        fall.snapshot().reanimationsdauer,
        const Duration(minutes: 5, seconds: 30),
      );
    });

    test('reports the wall-clock time of the last entry', () {
      final clock = FakeClock(wallTime: DateTime(2026, 10, 25, 8));
      final fall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(minutes: 7));
      fall.recordSchock();
      clock.advance(const Duration(hours: 1));

      expect(fall.letzterEintragZeitpunkt, DateTime(2026, 10, 25, 8, 7));
    });
  });

  group('Inaktivität', () {
    test('is not inactive up to exactly two hours after the last entry', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);
      clock.advance(const Duration(minutes: 10));
      fall.recordSchock();

      clock.advance(Reanimationsfall.inaktivitaetsGrenze);
      expect(fall.istInaktiv, isFalse);

      clock.advance(const Duration(milliseconds: 1));
      expect(fall.istInaktiv, isTrue);
    });

    test('counts from the Übernahme when nothing was recorded', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);

      clock.advance(Reanimationsfall.inaktivitaetsGrenze);
      expect(fall.istInaktiv, isFalse);
      clock.advance(const Duration(seconds: 1));
      expect(fall.istInaktiv, isTrue);
    });

    test('applies to a case in ROSC', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);
      clock.advance(const Duration(seconds: 30));
      fall.recordRosc();

      clock.advance(const Duration(hours: 2, seconds: 1));

      expect(fall.snapshot().zustand, ReanimationsfallZustand.rosc);
      expect(fall.istInaktiv, isTrue);
    });

    test('is judged on the latest effective entry', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);
      clock.advance(const Duration(minutes: 1));
      fall.recordSchock();
      clock.advance(const Duration(hours: 1, minutes: 50));
      final spaet = fall.recordSchock();
      clock.advance(const Duration(minutes: 20));
      expect(fall.istInaktiv, isFalse);

      fall.applyProtokollKorrektur(ProtokollEintragEntfernt(ziel: spaet));
      expect(fall.istInaktiv, isTrue);
    });

    test('a case that has ended is never inactive', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock);
      fall.endReanimationsfall(Beendigungsgrund.uebergabe);

      clock.advance(const Duration(hours: 5));

      expect(fall.istInaktiv, isFalse);
    });

    test('Demo-Modus ignores simulated time and ends on its own timeline', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock, demoMode: true);
      fall.advanceDemoTime(const Duration(hours: 3));
      fall.recordSchock();

      // Three simulated hours do not make the case inactive.
      clock.advance(const Duration(hours: 1, minutes: 59));
      expect(fall.istInaktiv, isFalse);

      clock.advance(const Duration(minutes: 2));
      expect(fall.istInaktiv, isTrue);

      fall.endReanimationsfallNichtAbgeschlossen();
      final snapshot = fall.snapshot();
      expect(snapshot.ende!.zeitpunkt, const Duration(hours: 3));
      expect(snapshot.reanimationsdauer, const Duration(hours: 3));
    });

    test('survives a restore from the persisted state', () {
      final clock = FakeClock();
      final fall = Reanimationsfall.start(clock: clock, demoMode: true);
      fall.advanceDemoTime(const Duration(minutes: 30));
      fall.recordSchock();
      clock.advance(const Duration(hours: 2, seconds: 1));

      final restored = Reanimationsfall.restore(
        clock: clock,
        state: fall.exportState(),
      );

      expect(restored.istInaktiv, isTrue);
      restored.endReanimationsfallNichtAbgeschlossen();
      expect(restored.snapshot().ende!.zeitpunkt, const Duration(minutes: 30));
    });
  });
}
