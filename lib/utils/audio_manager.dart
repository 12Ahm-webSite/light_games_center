import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  static final AudioPlayer _player = AudioPlayer();
  static bool _soundEnabled = true;

  static void toggleSound(bool enabled) {
    _soundEnabled = enabled;
  }

  static Future<void> playClick() async {
    if (!_soundEnabled) return;
    try {
      await _player.play(AssetSource('sounds/click.mp3'));
    } catch (e) {
      print('Error playing sound: $e');
    }
  }

  static Future<void> playWin() async {
    if (!_soundEnabled) return;
    try {
      await _player.play(AssetSource('sounds/win.mp3'));
    } catch (e) {
      print('Error playing sound: $e');
    }
  }

  static Future<void> playCoinFlip() async {
    if (!_soundEnabled) return;
    try {
      await _player.play(AssetSource('sounds/coin_flip.mp3'));
    } catch (e) {
      print('Error playing sound: $e');
    }
  }

  static Future<void> playDiceRoll() async {
    if (!_soundEnabled) return;
    try {
      await _player.play(AssetSource('sounds/dice_roll.mp3'));
    } catch (e) {
      print('Error playing sound: $e');
    }
  }
}