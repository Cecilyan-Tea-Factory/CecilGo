import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_models.dart';

/// Persists JWT session tokens and the signed-in user profile using
/// [FlutterSecureStorage], falling back gracefully to in-memory storage when
/// native plugins are unavailable (e.g., in headless widget/unit tests).
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _accessTokenKey = 'cecilgo_access_token';
  static const String _refreshTokenKey = 'cecilgo_refresh_token';
  static const String _userKey = 'cecilgo_user_profile';

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = <String, String>{};

  Future<void> _write(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _storage.write(key: key, value: value);
    } on MissingPluginException {
      // Expected in widget tests without platform channels.
    } on PlatformException {
      // Fallback already populated in memory.
    }
  }

  Future<String?> _read(String key) async {
    try {
      final stored = await _storage.read(key: key);
      if (stored != null) return stored;
    } on MissingPluginException {
      // Expected in widget tests without platform channels.
    } on PlatformException {
      // Fall back to in-memory value below.
    }
    return _memoryFallback[key];
  }

  Future<void> _delete(String key) async {
    _memoryFallback.remove(key);
    try {
      await _storage.delete(key: key);
    } on MissingPluginException {
      // Expected in widget tests without platform channels.
    } on PlatformException {
      // Ignore platform errors on delete.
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
