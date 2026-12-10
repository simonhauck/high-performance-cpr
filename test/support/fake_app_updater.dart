import 'package:flutter/foundation.dart';

import 'package:high_performance_cpr/features/update/domain/app_updater.dart';

/// An [AppUpdater] with a settable [isUpdateReady] that counts updates.
class FakeAppUpdater extends ChangeNotifier implements AppUpdater {
  FakeAppUpdater({this._isUpdateReady = false});

  bool _isUpdateReady;
  int applyCount = 0;

  @override
  bool get isUpdateReady => _isUpdateReady;

  set isUpdateReady(bool value) {
    _isUpdateReady = value;
    notifyListeners();
  }

  @override
  Future<void> applyUpdate() async {
    applyCount++;
  }
}
