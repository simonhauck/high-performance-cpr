import 'package:flutter/foundation.dart';

import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';

/// Used where the app cannot be installed: native builds and the VM.
class UnsupportedAppInstaller implements AppInstaller {
  const UnsupportedAppInstaller();

  @override
  InstallAction get action => InstallAction.none;

  @override
  Future<void> promptInstall() async {}

  @override
  void dispose() {}

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

AppInstaller createAppInstaller() => const UnsupportedAppInstaller();
