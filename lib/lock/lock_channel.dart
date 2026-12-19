import 'package:flutter/services.dart';

/// The Android side of the lock-screen kana (Kotlin `LockKanaService`):
/// start/stop the service, where to put the card PNGs, and the settings
/// screens of the guide. Every call is safe where no Android side exists
/// (tests, web): it answers as if the feature were off.
class LockChannel {
  const LockChannel();

  static const _channel = MethodChannel('com.wargasipil.japanese_flow/lock');

  /// Swapped for a fake in previews and tests.
  static LockChannel instance = const LockChannel();

  Future<T?> _call<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    }
  }

  /// The folder the service picks PNGs from. Flutter writes the cards there.
  Future<String?> cardsFolder() => _call<String>('cardsFolder');

  /// Starts the service (and keeps it on across reboots).
  Future<bool> start() async => await _call<bool>('start') ?? false;

  /// Stops it, and leaves the current lock-screen picture as it is.
  Future<void> stop() => _call<void>('stop');

  Future<bool> isRunning() async => await _call<bool>('isRunning') ?? false;

  /// Asks for the notification permission (Android 13+); the service works
  /// without it, only its quiet notification hides.
  Future<void> requestNotifications() => _call<void>('requestNotifications');

  /// Opens the system screen to let the app run without battery limits.
  Future<bool> openBatterySettings() async =>
      await _call<bool>('openBatterySettings') ?? false;

  /// Opens the app's own page in Settings (battery, notifications).
  Future<bool> openAppSettings() async =>
      await _call<bool>('openAppSettings') ?? false;
}
