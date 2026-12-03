import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:high_performance_cpr/app.dart';
import 'package:high_performance_cpr/ui/theme/app_font.dart';

/// Debug builds skip the automatic first-start dialogs, because on the web
/// every debug run starts a fresh browser profile. Pass
/// `--dart-define=FIRST_START_DIALOGS=true` to show them anyway.
const bool _firstStartDialogsInDebug = bool.fromEnvironment(
  'FIRST_START_DIALOGS',
);

void main() {
  registerAppFontLicense();
  runApp(
    const HpCprApp(
      showFirstStartDialogs: !kDebugMode || _firstStartDialogsInDebug,
    ),
  );
}
