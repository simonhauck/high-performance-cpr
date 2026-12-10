import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'package:high_performance_cpr/core/vibrator.dart';

Vibrator createVibrator() => const WebVibrator();

/// Vibrates through `navigator.vibrate`.
///
/// Works in Chromium-based browsers on Android. The browser only vibrates
/// after a user interaction and while the page is visible; a refused call is
/// ignored. iOS and WebKit do not support it.
class WebVibrator implements Vibrator {
  const WebVibrator();

  static const _duration = 500;

  @override
  Future<void> vibrate() async {
    try {
      web.window.navigator.vibrate(_duration.toJS);
    } catch (_) {
      // Best effort only.
    }
  }

  @override
  Future<bool> isSupported() async {
    try {
      return web.window.navigator.hasProperty('vibrate'.toJS).toDart;
    } catch (_) {
      return false;
    }
  }
}
