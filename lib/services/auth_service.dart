
import '../models/user.dart';
import 'api_client.dart';
import 'token_storage.dart';


class AuthService {
  AuthService({
    ApiClient? apiClient,
    TokenStorage? tokenStorage,
  })  : _api = apiClient ?? ApiClient(),
        _storage = tokenStorage ?? TokenStorage();

  final ApiClient _api;
  final TokenStorage _storage;

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _api.post(
      '/register',
      authenticated: false,
      body: {
        'name': name,
        'email': email,
        'password': password,
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw const ApiException('Respons register tidak valid.');
    }

    return User.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(
      '/login',
      authenticated: false,
      body: {
        'email': email,
        'password': password,
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw const ApiException('Respons login tidak valid.');
    }

    final data = Map<String, dynamic>.from(response['data']);

    final token = data['token']?.toString();
    final userData = data['user'];

    if (token == null || token.isEmpty || userData is! Map) {
      throw const ApiException('Data login dari server tidak lengkap.');
    }

    final user = User.fromJson(
      Map<String, dynamic>.from(userData),
    );

    await _storage.saveSession(
      token: token,
      user: user,
    );

    return user;
  }

  Future<void> logout() async {
    try {
      await _api.post('/logout');
    } finally {
      await _storage.clear();
    }
  }
}
