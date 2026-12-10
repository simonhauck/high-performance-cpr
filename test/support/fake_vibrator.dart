import 'package:high_performance_cpr/core/vibrator.dart';

class FakeVibrator implements Vibrator {
  int calls = 0;
  bool supported = true;

  @override
  Future<void> vibrate() async {
    calls++;
  }

  @override
  Future<bool> isSupported() async => supported;
}
