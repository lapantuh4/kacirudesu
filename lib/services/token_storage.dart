import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../models/user.dart';

/// Penyimpanan sesi + profil pengguna.
///
/// Sesi (token) dikelola oleh Supabase Auth secara otomatis dan dipulihkan
/// saat aplikasi dibuka kembali. Profil (nama/role) disimpan lokal sebagai
/// cache dan bisa diambil ulang dari tabel `public.users`.
class TokenStorage {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  static User? _cachedUser;

  SupabaseClient get _client => Supabase.instance.client;

  Future<String?> readToken() async {
    return _client.auth.currentSession?.accessToken;
  }

  Future<User?> readUser() async {
    if (_client.auth.currentSession == null) return null;

    if (_cachedUser != null) return _cachedUser;

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);

        if (decoded is Map) {
          final user = User.fromJson(Map<String, dynamic>.from(decoded));
          _cachedUser = user;
          return user;
        }
      } on FormatException {
        // Cache rusak: ambil ulang dari database di bawah.
      }
    }

    return fetchProfile();
  }

  /// Mengambil profil terbaru dari tabel `public.users` berdasarkan auth id.
  Future<User?> fetchProfile({String? authId}) async {
    final uid = authId ?? _client.auth.currentUser?.id;

    if (uid == null) return null;

    final row = await _client
        .from('users')
        .select('id,name,email,role')
        .eq('auth_id', uid)
        .maybeSingle();

    if (row == null) return null;

    final user = User.fromJson(row);
    await saveSession(token: await readToken() ?? '', user: user);

    return user;
  }

  Future<void> saveSession({required String token, required User user}) async {
    _cachedUser = user;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));

    if (token.isNotEmpty) {
      await prefs.setString(_tokenKey, token);
    }
  }

  Future<bool> hasSession() async => _client.auth.currentSession != null;

  Future<void> clear() async {
    _cachedUser = null;

    try {
      await _client.auth.signOut();
    } catch (_) {
      // Abaikan: tetap bersihkan cache lokal di bawah.
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
