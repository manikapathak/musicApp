import 'package:flutter/foundation.dart';

class ServerConstant {
  // If you run the app on a physical Android device, override this value with:
  // flutter run --dart-define=ANDROID_SERVER_HOST=<your-computer-ip>
  static const String _androidHost =
      String.fromEnvironment('ANDROID_SERVER_HOST', defaultValue: '10.0.2.2');
  static const String _defaultHost =
      String.fromEnvironment('SERVER_HOST', defaultValue: '127.0.0.1');

  static String get serverURL {
    final host = defaultTargetPlatform == TargetPlatform.android
        ? _androidHost
        : _defaultHost;
    return 'http://$host:8001';
  }
}
