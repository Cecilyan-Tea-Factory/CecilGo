import 'package:flutter/foundation.dart';

/// Central API endpoint configuration for the CecilGo backend.
///
/// Override at build/run time with:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api`
abstract final class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl.endsWith('/')
          ? _envBaseUrl.substring(0, _envBaseUrl.length - 1)
          : _envBaseUrl;
    }

    if (kIsWeb) {
      final host = Uri.base.host.isNotEmpty ? Uri.base.host : 'localhost';
      final scheme = Uri.base.scheme == 'https' ? 'https' : 'http';
      return '$scheme://$host:5000/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      // Standard Android Emulator loopback to host machine
      return 'http://10.0.2.2:5000/api';
    }

    return 'http://localhost:5000/api';
  }

  static const Duration requestTimeout = Duration(seconds: 15);
}
