import 'package:flutter/foundation.dart';

import 'package:high_performance_cpr/features/update/domain/app_updater.dart';

/// Used where the app does not update itself: native builds and the VM.
class UnsupportedAppUpdater implements AppUpdater {
  const UnsupportedAppUpdater();

  @override
  bool get isUpdateReady => false;

  @override
  Future<void> applyUpdate() async {}

  @override
  void dispose() {}

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

AppUpdater createAppUpdater() => const UnsupportedAppUpdater();
