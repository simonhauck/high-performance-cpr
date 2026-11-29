import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/adrenalin.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/rhythmusanalyse.dart';

import '../../../support/fake_clock.dart';

void main() {
  group('Adrenalin', () {
    test('recording a dose starts and restarts the 3-5 minute window', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      clock.advance(const Duration(seconds: 10));
      reanimationsfall.recordAdrenalin();

      var snapshot = reanimationsfall.snapshot();
      expect(snapshot.adrenalinGaben, hasLength(1));
      expect(
        snapshot.adrenalinGaben.single.zeitpunkt,
        const Duration(seconds: 10),
      );
      expect(snapshot.adrenalinGaben.single.dosisMg, 1);
      expect(snapshot.letzteAdrenalinGabe, isNotNull);
      expect(snapshot.adrenalinSeitLetzterGabe, Duration.zero);
      expect(
        snapshot.adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.wartet,
      );

      clock.advance(const Duration(minutes: 2, seconds: 59));
      expect(
        reanimationsfall.snapshot().adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.wartet,
      );

      clock.advance(const Duration(seconds: 1));
      snapshot = reanimationsfall.snapshot();
      expect(snapshot.adrenalinSeitLetzterGabe, const Duration(minutes: 3));
      expect(
        snapshot.adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.faellig,
      );

      clock.advance(const Duration(minutes: 2));
      expect(
        reanimationsfall.snapshot().adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.faellig,
      );

      clock.advance(const Duration(seconds: 1));
      expect(
        reanimationsfall.snapshot().adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.ueberfaellig,
      );

      reanimationsfall.recordAdrenalin();
      snapshot = reanimationsfall.snapshot();
      expect(snapshot.adrenalinGaben, hasLength(2));
      expect(
        snapshot.letzteAdrenalinGabe!.zeitpunkt,
        const Duration(minutes: 5, seconds: 11),
      );
      expect(snapshot.adrenalinSeitLetzterGabe, Duration.zero);
      expect(
        snapshot.adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.wartet,
      );
    });

    test('the Zeitfenster continues during the Analysephase', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      reanimationsfall.recordAdrenalin();
      clock.advance(const Duration(minutes: 1));
      reanimationsfall.enterAnalysephase();
      clock.advance(const Duration(minutes: 2));

      final snapshot = reanimationsfall.snapshot();
      expect(snapshot.pauseDuration, const Duration(minutes: 2));
      expect(snapshot.adrenalinSeitLetzterGabe, const Duration(minutes: 3));
      expect(
        snapshot.adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.faellig,
      );
    });

    test('pauses the Zeitfenster during ROSC and resumes it with the '
        'Reanimationswiederbeginn', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);
      reanimationsfall.recordAdrenalin();

      clock.advance(const Duration(minutes: 2));
      reanimationsfall.recordRosc();
      clock.advance(const Duration(minutes: 10));

      final rosc = reanimationsfall.snapshot();
      expect(rosc.adrenalinSeitLetzterGabe, const Duration(minutes: 2));
      expect(
        rosc.adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.wartet,
      );

      reanimationsfall.resumeResuscitation();
      clock.advance(const Duration(minutes: 1));

      final resumed = reanimationsfall.snapshot();
      expect(resumed.adrenalinSeitLetzterGabe, const Duration(minutes: 3));
      expect(
        resumed.adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.faellig,
      );
    });

    test('removing the only dose clears the Zeitfenster', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      final ref = reanimationsfall.recordAdrenalin();
      reanimationsfall.applyProtokollKorrektur(
        ProtokollEintragEntfernt(ziel: ref),
      );

      final snapshot = reanimationsfall.snapshot();
      expect(snapshot.letzteAdrenalinGabe, isNull);
      expect(
        snapshot.adrenalinZeitfensterZustand,
        AdrenalinZeitfensterZustand.keine,
      );
    });

    test(
      'a shockable result makes Adrenalin due at the profile shock count',
      () {
        for (final (profil, threshold) in [
          (Leitlinienprofil.aha2025, 2),
          (Leitlinienprofil.erc2025, 3),
        ]) {
          final clock = FakeClock();
          final reanimationsfall = Reanimationsfall.start(
            clock: clock,
            leitlinienprofil: profil,
          );

          reanimationsfall.enterAnalysephase();
          reanimationsfall.completeRhythmusanalyse(
            RhythmusanalyseErgebnis.kammerflimmern,
          );

          for (var schock = 1; schock < threshold; schock++) {
            reanimationsfall.recordSchock();
            expect(
              reanimationsfall.snapshot().istErsteAdrenalinGabeFaellig,
              isFalse,
              reason: '$profil after $schock Schocks',
            );
          }

          reanimationsfall.recordSchock();
          final snapshot = reanimationsfall.snapshot();
          expect(
            snapshot.istErsteAdrenalinGabeFaellig,
            isTrue,
            reason: '$profil at $threshold Schocks',
          );
          expect(snapshot.adrenalinGaben, isEmpty);
        }
      },
    );
  });
}
