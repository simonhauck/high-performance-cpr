import 'package:flutter/foundation.dart';

/// Reports a new version of the web app and switches to it.
///
/// On the web, a new version downloads in the background while the current
/// one keeps running. Listeners are notified when [isUpdateReady] changes.
abstract interface class AppUpdater implements Listenable {
  /// Whether a new version is completely downloaded and waiting.
  bool get isUpdateReady;

  /// Activates the waiting version and restarts the app with it.
  Future<void> applyUpdate();

  /// Releases the browser listeners.
  void dispose();
}
