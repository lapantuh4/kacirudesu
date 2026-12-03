import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kaciru_desu/services/api_client.dart';
import 'package:kaciru_desu/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('GET mengirim Bearer token dan mem-parse JSON sukses', () async {
    SharedPreferences.setMockInitialValues({'auth_token': '9|token-abc'});

    late http.Request captured;
    final client = ApiClient(
      tokenStorage: TokenStorage(),
      httpClient: MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({'success': true, 'data': {'total': 13}}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final result = await client.get('/products', query: {'page': 2});

    expect(captured.method, 'GET');
    expect(captured.url.path, '/api/products');
    expect(captured.url.queryParameters['page'], '2');
    expect(captured.headers['Authorization'], 'Bearer 9|token-abc');
    expect(captured.headers['Accept'], 'application/json');
    expect(result['data']['total'], 13);
  });

  test('error 409 stok mengekstrak errors.items', () async {
    final client = ApiClient(
      tokenStorage: TokenStorage(),
      httpClient: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'Stok produk tidak mencukupi.',
            'errors': {
              'items': ['Stok es teh tidak mencukupi (diminta 60, tersedia 58).'],
            },
          }),
          409,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    try {
      await client.post('/transactions', body: {'items': []});
      fail('Harus melempar ApiException');
    } on ApiException catch (error) {
      expect(error.statusCode, 409);
      expect(error.isConflict, isTrue);
      expect(error.message, 'Stok produk tidak mencukupi.');
      expect(error.detailMessage, contains('Stok es teh'));
    }
  });

  test('401 Unauthenticated diterjemahkan', () async {
    final client = ApiClient(
      tokenStorage: TokenStorage(),
      httpClient: MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Unauthenticated.'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    try {
      await client.get('/dashboard');
      fail('Harus melempar ApiException');
    } on ApiException catch (error) {
      expect(error.isUnauthorized, isTrue);
      expect(error.message, 'Sesi login sudah berakhir. Silakan login kembali.');
    }
  });

  test('kegagalan koneksi menjadi ApiException', () async {
    final client = ApiClient(
      tokenStorage: TokenStorage(),
      httpClient: MockClient((request) async {
        throw http.ClientException('Connection refused');
      }),
    );

    try {
      await client.get('/dashboard');
      fail('Harus melempar ApiException');
    } on ApiException catch (error) {
      expect(error.statusCode, isNull);
      expect(error.message, contains('Tidak dapat terhubung ke server'));
    }
  });
}
