import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';

/// The state `web/index.html` keeps on `window.__hpInstall`. The script runs
/// before Flutter boots, because `beforeinstallprompt` can fire early.
extension type _InstallState._(JSObject _) implements JSObject {
  external _BeforeInstallPromptEvent? prompt;
  external bool installed;
}

extension type _BeforeInstallPromptEvent._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> prompt();
}

@JS('__hpInstall')
external _InstallState? get _installState;

const _changeEvent = 'hp-install-change';

AppInstaller createAppInstaller() => WebAppInstaller();

/// Installs the app in the browser through the captured install prompt.
class WebAppInstaller extends ChangeNotifier implements AppInstaller {
  WebAppInstaller() {
    web.window.addEventListener(_changeEvent, _onChange);
  }

  late final InstallPlatform _platform = detectInstallPlatform(
    userAgent: web.window.navigator.userAgent,
    platform: web.window.navigator.platform,
    maxTouchPoints: web.window.navigator.maxTouchPoints,
  );

  late final JSFunction _onChange = ((web.Event _) => notifyListeners()).toJS;

  bool get _isStandalone {
    if (web.window.matchMedia('(display-mode: standalone)').matches) {
      return true;
    }
    // iOS reports home-screen apps through a non-standard property.
    final standalone = (web.window.navigator as JSObject).getProperty<JSAny?>(
      'standalone'.toJS,
    );
    return standalone.dartify() == true;
  }

  @override
  InstallAction get action => resolveInstallAction(
    platform: _platform,
    isInstalled: _isStandalone || (_installState?.installed ?? false),
    hasNativePrompt: _installState?.prompt != null,
  );

  @override
  Future<void> promptInstall() async {
    final state = _installState;
    final event = state?.prompt;
    if (state == null || event == null) return;

    // A prompt event can be used once; the browser fires a new one later.
    state.prompt = null;
    try {
      await event.prompt().toDart;
    } catch (_) {
      // Ignore a refused prompt; the manual steps stay available.
    }
    notifyListeners();
  }

  @override
  void dispose() {
    web.window.removeEventListener(_changeEvent, _onChange);
    super.dispose();
  }
}
