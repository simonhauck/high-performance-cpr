import 'package:flutter/foundation.dart';

import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';

/// An [AppInstaller] with a settable [action] that counts native prompts.
class FakeAppInstaller extends ChangeNotifier implements AppInstaller {
  FakeAppInstaller([this._action = InstallAction.none]);

  InstallAction _action;
  int promptCount = 0;

  @override
  InstallAction get action => _action;

  set action(InstallAction value) {
    _action = value;
    notifyListeners();
  }

  @override
  Future<void> promptInstall() async {
    promptCount++;
  }
}
