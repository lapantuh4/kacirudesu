import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

/// Penyimpanan token Sanctum dan data user hasil login.
///
/// Token disimpan apa adanya (format `id|plainTextToken`) dan dikirim kembali
/// sebagai header `Authorization: Bearer <token>`.
class TokenStorage {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);

    if (token == null || token.isEmpty) return null;

    return token;
  }

  Future<User?> readUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);

    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);

      if (decoded is Map) {
        return User.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return null;
    }

    return null;
  }

  Future<void> saveSession({required String token, required User user}) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<bool> hasSession() async {
    final token = await readToken();
    return token != null;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
