import 'package:vibration/vibration.dart';

import 'package:high_performance_cpr/core/vibrator.dart';

Vibrator createVibrator() => const PlatformVibrator();

/// Vibrates the device directly, independent of the touch feedback setting.
///
/// The `vibration` plugin uses the alarm audio usage on Android, so it also
/// vibrates in silent mode.
class PlatformVibrator implements Vibrator {
  const PlatformVibrator();

  static const _duration = Duration(milliseconds: 500);

  @override
  Future<void> vibrate() async {
    try {
      await Vibration.vibrate(duration: _duration.inMilliseconds);
    } catch (_) {
      // Best effort only.
    }
  }

  @override
  Future<bool> isSupported() async {
    try {
      return await Vibration.hasVibrator();
    } catch (_) {
      return false;
    }
  }
}
