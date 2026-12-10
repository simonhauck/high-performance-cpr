/// Signals a due action to the Zeitnehmer by vibration.
abstract interface class Vibrator {
  /// Vibrates once. Never throws: a missing vibration motor must not interrupt
  /// the Reanimationsfall.
  Future<void> vibrate();

  /// Whether this device or browser can vibrate at all.
  Future<bool> isSupported();
}
