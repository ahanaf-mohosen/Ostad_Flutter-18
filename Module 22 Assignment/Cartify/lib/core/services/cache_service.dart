import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists authentication token and user profile data locally.
class CacheService {
  CacheService._();

  static final CacheService instance = CacheService._();

  static const String _tokenKey = 'access_token';
  static const String _userKey = 'user_profile';

  String? _inMemoryToken;
  Map<String, dynamic>? _inMemoryUser;

  Future<void> saveAccessToken(String token) async {
    _inMemoryToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getAccessToken() async {
    if (_inMemoryToken != null) return _inMemoryToken;
    final prefs = await SharedPreferences.getInstance();
    _inMemoryToken = prefs.getString(_tokenKey);
    return _inMemoryToken;
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> saveUserMap(Map<String, dynamic> userMap) async {
    _inMemoryUser = userMap;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(userMap));
  }

  Future<Map<String, dynamic>?> getUserMap() async {
    if (_inMemoryUser != null) return _inMemoryUser;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _inMemoryUser = decoded;
        return decoded;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Clears stored token and user info on logout.
  Future<void> clearAccessToken() async {
    _inMemoryToken = null;
    _inMemoryUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
