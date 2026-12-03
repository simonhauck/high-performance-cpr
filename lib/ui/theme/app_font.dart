import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The bundled UI font (Roboto, Apache License 2.0). It ships as an asset so
/// the web app needs no font download from Google servers.
const appFontFamily = 'Roboto';

const _licenseAsset = 'assets/fonts/Roboto_LICENSE.txt';

/// Adds the font license to the app licenses (the licenses page and the web
/// `NOTICES` file).
void registerAppFontLicense() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString(_licenseAsset);
    yield LicenseEntryWithLineBreaks([appFontFamily], text);
  });
}
