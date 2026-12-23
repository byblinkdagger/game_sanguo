import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class GameWindow {
  static bool get canShareImage =>
      defaultTargetPlatform == TargetPlatform.android;
  static Future<bool> shareImage(Uint8List png) async =>
      await _channel.invokeMethod<bool>('shareImage', png) ?? false;
  static bool get windows => defaultTargetPlatform == TargetPlatform.windows;
  static const _channel = MethodChannel('sanguo/window');
  static Future<void> orient(bool vertical) => windows
      ? Future<void>.value()
      : SystemChrome.setPreferredOrientations(
          vertical
              ? [DeviceOrientation.portraitUp]
              : [
                  DeviceOrientation.landscapeLeft,
                  DeviceOrientation.landscapeRight,
                ],
        );
  static void listen(void Function(bool)? callback) {
    if (windows) return;
    _channel.setMethodCallHandler(
      callback == null
          ? null
          : (call) async {
              if (call.method == 'pipChanged') callback(call.arguments == true);
            },
    );
  }

  static Future<void> cue(String name) async {
    try {
      await _channel.invokeMethod<void>('cue', name);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  static Future<bool> mini() async {
    try {
      return await _channel.invokeMethod<bool>('pip') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<void> dim(bool on) async {
    if (windows) return;
    try {
      await _channel.invokeMethod('dim', on);
    } on MissingPluginException {
      return;
    }
  }
}
