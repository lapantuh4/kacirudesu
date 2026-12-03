import 'package:flutter_test/flutter_test.dart';
import 'package:kaciru_desu/config/api_config.dart';

const _override = String.fromEnvironment('API_BASE_URL');

void main() {
  test(
    'base URL mengikuti API_BASE_URL dan menormalkan akhiran /api/',
    () {
      expect(ApiConfig.baseUrl, 'https://contoh.ngrok-free.app');
      expect(ApiConfig.apiBaseUrl, 'https://contoh.ngrok-free.app/api');
    },
    skip: _override.isEmpty
        ? 'Jalankan dengan --dart-define=API_BASE_URL=https://contoh.ngrok-free.app/api/'
        : false,
  );
}
