import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_models.dart';

/// Persists JWT session tokens and the signed-in user profile using
/// [FlutterSecureStorage], falling back gracefully to in-memory storage when
/// native plugins are unavailable (e.g., in headless widget/unit tests).
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(),
        _memoryOnly = false;

  /// Pure in-memory storage (useful for unit/widget tests).
  TokenStorage.inMemory()
      : _storage = null,
        _memoryOnly = true;

  static const String _accessTokenKey = 'cecilgo_access_token';
  static const String _refreshTokenKey = 'cecilgo_refresh_token';
  static const String _userKey = 'cecilgo_user_profile';
  static const Duration _ioTimeout = Duration(seconds: 3);

  final FlutterSecureStorage? _storage;
  final bool _memoryOnly;
  final Map<String, String> _memoryFallback = <String, String>{};

  Future<void> _write(String key, String value) async {
    _memoryFallback[key] = value;
    if (_memoryOnly || _storage == null) return;
    try {
      await _storage.write(key: key, value: value).timeout(_ioTimeout);
    } on MissingPluginException {
      // Expected in widget tests without platform channels.
    } on PlatformException {
      // Fallback already populated in memory.
    } catch (_) {
      // Never block authentication on storage channel errors/timeouts.
    }
  }

  Future<String?> _read(String key) async {
    if (_memoryOnly || _storage == null) return _memoryFallback[key];
    try {
      final stored = await _storage.read(key: key).timeout(_ioTimeout);
      if (stored != null) return stored;
    } on MissingPluginException {
      // Expected in widget tests without platform channels.
    } on PlatformException {
      // Fall back to in-memory value below.
    } catch (_) {
      // Fall back to in-memory value below.
    }
    return _memoryFallback[key];
  }

  Future<void> _delete(String key) async {
    _memoryFallback.remove(key);
    if (_memoryOnly || _storage == null) return;
    try {
      await _storage.delete(key: key).timeout(_ioTimeout);
    } on MissingPluginException {
      // Expected in widget tests without platform channels.
    } on PlatformException {
      // Ignore platform errors on delete.
    } catch (_) {
      // Ignore storage errors on delete.
    }
  }

  Future<void> saveSession(AuthResponse session) async {
    await Future.wait([
      _write(_accessTokenKey, session.accessToken),
      _write(_refreshTokenKey, session.refreshToken),
      _write(_userKey, jsonEncode(session.user.toJson())),
    ]);
  }

  Future<String?> getAccessToken() => _read(_accessTokenKey);

  Future<String?> getRefreshToken() => _read(_refreshTokenKey);

  Future<CecilGoUser?> getCachedUser() async {
    final raw = await _read(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return CecilGoUser.fromJson(decoded);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> clearSession() async {
    await Future.wait([
      _delete(_accessTokenKey),
      _delete(_refreshTokenKey),
      _delete(_userKey),
    ]);
  }
}
