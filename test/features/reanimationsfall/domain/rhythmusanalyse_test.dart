import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/rhythmusanalyse.dart';

import '../../../support/fake_clock.dart';

void main() {
  group('Rhythmusanalyse history', () {
    test('keeps the result history across cycles', () {
      final clock = FakeClock();
      final reanimationsfall = Reanimationsfall.start(clock: clock);

      reanimationsfall.enterAnalysephase();
      reanimationsfall.completeRhythmusanalyse(
        RhythmusanalyseErgebnis.kammerflimmern,
      );

      clock.advance(const Duration(minutes: 2));
      reanimationsfall.enterAnalysephase();
      reanimationsfall.completeRhythmusanalyse(
        RhythmusanalyseErgebnis.asystolie,
      );

      final snapshot = reanimationsfall.snapshot();
      final entries = snapshot.rhythmusanalyseEintraege;
      expect(entries, hasLength(2));
      expect(entries.first.ergebnis, RhythmusanalyseErgebnis.kammerflimmern);
      expect(entries.last.ergebnis, RhythmusanalyseErgebnis.asystolie);
    });
  });
}
