import 'package:vibration/vibration.dart';

class VibrationService {
  static bool _vibrationEnabled = true;

  static void toggleVibration(bool enabled) {
    _vibrationEnabled = enabled;
  }

  static Future<void> vibrate() async {
    if (!_vibrationEnabled) return;
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 100);
    }
  }

  static Future<void> vibrateWin() async {
    if (!_vibrationEnabled) return;
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [0, 100, 200, 100]);
    }
  }

  static Future<void> vibrateError() async {
    if (!_vibrationEnabled) return;
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [0, 50, 100, 50]);
    }
  }
}