import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/ui/theme/app_font.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('registers the Roboto license with the app licenses', () async {
    registerAppFontLicense();

    final entries = await LicenseRegistry.licenses.toList();
    final roboto = entries.where((e) => e.packages.contains('Roboto'));

    expect(roboto, isNotEmpty);
    expect(
      roboto.first.paragraphs.map((p) => p.text).join(' '),
      contains('Apache License'),
    );
    // The web test runner cannot read the bundled asset.
  }, skip: kIsWeb);
}
