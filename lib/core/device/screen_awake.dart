import 'package:flutter/services.dart';

/// Keeps the screen awake during the panic sequence and breathing, so the
/// phone does not go dark in the middle of the worst moment. One small
/// platform channel: Android FLAG_KEEP_SCREEN_ON, iOS idle timer off.
/// Fails silently anywhere the channel is missing (tests, desktop).
class ScreenAwake {
  ScreenAwake._();

  static const MethodChannel _channel =
      MethodChannel('com.roidnet.anxietytoolkit/screen_awake');

  static Future<void> set(bool on) async {
    try {
      await _channel.invokeMethod<void>('setKeepScreenOn', {'on': on});
    } catch (_) {
      // Best effort only; the exercise must never break over this.
    }
  }
}
