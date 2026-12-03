import 'package:flutter/foundation.dart';

/// The kind of browser the web app runs in, as far as installation cares.
enum InstallPlatform {
  /// Safari on macOS, Firefox, other browsers, and native builds.
  unsupported,

  /// Chrome, Edge, and other Chromium browsers (not on iOS).
  chromium,

  /// Any browser on iPhone and iPad; they all use the iOS share sheet.
  ios,
}

/// What the install option does when it is used.
enum InstallAction {
  /// There is nothing to install: unsupported platform or already installed.
  none,

  /// Chromium has a captured `beforeinstallprompt`: show the native dialog.
  nativePrompt,

  /// Chromium without an available prompt: explain the manual steps.
  chromiumSteps,

  /// iOS has no install API: explain the share-sheet steps.
  iosSteps,
}

/// Decides the install action from the platform and the install state.
InstallAction resolveInstallAction({
  required InstallPlatform platform,
  required bool isInstalled,
  required bool hasNativePrompt,
}) {
  if (isInstalled) return InstallAction.none;
  return switch (platform) {
    InstallPlatform.unsupported => InstallAction.none,
    InstallPlatform.ios => InstallAction.iosSteps,
    InstallPlatform.chromium =>
      hasNativePrompt
          ? InstallAction.nativePrompt
          : InstallAction.chromiumSteps,
  };
}

/// Classifies the browser from its user agent.
///
/// iPadOS reports a desktop Mac, so [platform] and [maxTouchPoints] tell it
/// apart from a real Mac.
InstallPlatform detectInstallPlatform({
  required String userAgent,
  String platform = '',
  int maxTouchPoints = 0,
}) {
  final isIos =
      RegExp(r'iPhone|iPad|iPod').hasMatch(userAgent) ||
      (platform == 'MacIntel' && maxTouchPoints > 1);
  if (isIos) return InstallPlatform.ios;
  // Safari and Firefox do not carry a Chrome/ token; Chromium browsers do.
  if (RegExp(r'Chrome/|Chromium/|Edg/|EdgA/').hasMatch(userAgent)) {
    return InstallPlatform.chromium;
  }
  return InstallPlatform.unsupported;
}

/// Installs the web app and reports whether that is possible.
///
/// Listeners are notified when [action] changes, for example when the browser
/// offers the install prompt or the app was installed.
abstract interface class AppInstaller implements Listenable {
  InstallAction get action;

  /// Shows the native install dialog; only meaningful for
  /// [InstallAction.nativePrompt].
  Future<void> promptInstall();

  /// Releases the browser listeners.
  void dispose();
}
