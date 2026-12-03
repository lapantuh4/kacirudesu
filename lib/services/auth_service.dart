import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../models/user.dart';
import 'api_client.dart';
import 'token_storage.dart';

/// Autentikasi memakai Supabase Auth.
///
/// - Login/register memakai `auth.users` (Supabase Auth).
/// - Profil (nama, role) disimpan di tabel `public.users` yang otomatis
///   disinkronkan lewat trigger database.
class AuthService {
  AuthService({TokenStorage? tokenStorage})
      : _storage = tokenStorage ?? TokenStorage();

  final TokenStorage _storage;

  SupabaseClient get _client => Supabase.instance.client;

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'name': name.trim()},
      );

      final uid = response.user?.id;

      if (uid == null) {
        throw const ApiException('Registrasi gagal. Coba lagi.');
      }

      final user = await _storage.fetchProfile(authId: uid);

      if (user == null) {
        throw const ApiException('Profil pengguna tidak ditemukan.');
      }

      await _storage.saveSession(
        token: response.session?.accessToken ?? '',
        user: user,
      );

      return user;
    } on AuthException catch (error) {
      throw toApiException(error);
    } on PostgrestException catch (error) {
      throw toApiException(error);
    }
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final uid = response.user?.id;

      if (uid == null) {
        throw const ApiException('Login gagal. Coba lagi.');
      }

      final user = await _storage.fetchProfile(authId: uid);

      if (user == null) {
        throw const ApiException('Profil pengguna tidak ditemukan.');
      }

      await _storage.saveSession(
        token: response.session?.accessToken ?? '',
        user: user,
      );

      return user;
    } on AuthException catch (error) {
      throw toApiException(error);
    } on PostgrestException catch (error) {
      throw toApiException(error);
    }
  }

  Future<void> logout() async {
    await _storage.clear();
  }
}
