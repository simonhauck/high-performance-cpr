import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'package:high_performance_cpr/features/update/domain/app_updater.dart';

/// The state `web/index.html` keeps on `window.__hpUpdate`. The script
/// registers the service worker before Flutter boots, because a new version
/// can already be waiting at that point.
extension type _UpdateState._(JSObject _) implements JSObject {
  external bool get waiting;

  /// Activates the waiting service worker; the page reloads once it has
  /// taken control.
  external void activate();
}

@JS('__hpUpdate')
external _UpdateState? get _updateState;

const _changeEvent = 'hp-update-change';

AppUpdater createAppUpdater() => WebAppUpdater();

/// Updates the web app through its service worker.
class WebAppUpdater extends ChangeNotifier implements AppUpdater {
  WebAppUpdater() {
    web.window.addEventListener(_changeEvent, _onChange);
  }

  late final JSFunction _onChange = ((web.Event _) => notifyListeners()).toJS;

  @override
  bool get isUpdateReady => _updateState?.waiting ?? false;

  @override
  Future<void> applyUpdate() async => _updateState?.activate();

  @override
  void dispose() {
    web.window.removeEventListener(_changeEvent, _onChange);
    super.dispose();
  }
}
