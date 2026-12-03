import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'dart:typed_data';
import '../config/api_config.dart';
import 'token_storage.dart';
import 'session_manager.dart';

/// Error terstruktur dari API Laravel.
///
/// Laravel mengirim error dalam bentuk:
/// `{ "success": false, "message": "...", "errors": { ... } }`
/// untuk validasi, atau `{ "message": "Unauthenticated." }` untuk 401.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic> errors;

  const ApiException(this.message, {this.statusCode, this.errors = const {}});

  bool get isUnauthorized => statusCode == 401;
  bool get isValidationError => statusCode == 422;
  bool get isConflict => statusCode == 409;

  /// Pesan pertama dari `errors`, jika ada. Berguna untuk error stok 409
  /// dan validasi 422.
  String get detailMessage {
    for (final value in errors.values) {
      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }
      if (value is String && value.isNotEmpty) {
        return value;
      }
    }

    return message;
  }

  @override
  String toString() {
    final code = statusCode == null ? '' : ' ($statusCode)';
    return 'ApiException$code: $message';
  }
}

/// Pembungkus HTTP untuk seluruh endpoint Laravel.
///
/// - Selalu mengirim `Accept: application/json`.
/// - Menambahkan token Bearer otomatis jika ada sesi.
/// - Mengubah respons error Laravel menjadi [ApiException].
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    TokenStorage? tokenStorage,
    Duration? timeout,
  }) : _http = httpClient ?? http.Client(),
       _tokenStorage = tokenStorage ?? TokenStorage(),
       _timeout = timeout ?? const Duration(seconds: 20);

  final http.Client _http;
  final TokenStorage _tokenStorage;
  final Duration _timeout;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool authenticated = true,
  }) {
    return _send(
      'GET',
      path,
      query: query,
      authenticated: authenticated,
    );
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool authenticated = true,
  }) {
    return _send(
      'POST',
      path,
      body: body,
      query: query,
      authenticated: authenticated,
    );
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool authenticated = true,
  }) {
    return _send(
      'PUT',
      path,
      body: body,
      query: query,
      authenticated: authenticated,
    );
  }

  Future<dynamic> delete(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool authenticated = true,
  }) {
    return _send(
      'DELETE',
      path,
      body: body,
      query: query,
      authenticated: authenticated,
    );
  }

        Future<dynamic> postMultipart(
          String path, {
          required Map<String, String> fields,
          required Map<String, Uint8List> files,
          required Map<String, String> filenames,
          bool authenticated = true,
        }) {
          return _sendMultipart(
            path,
            fields: fields,
            files: files,
            filenames: filenames,
            authenticated: authenticated,
          );
        }

          Future<dynamic> putMultipart(
          String path, {
          required Map<String, String> fields,
          required Map<String, Uint8List> files,
          required Map<String, String> filenames,
          bool authenticated = true,
        }) {
          return _sendMultipart(
            path,
            fields: {
              ...fields,
              '_method': 'PUT',
            },
            files: files,
            filenames: filenames,
            authenticated: authenticated,
          );
        }

  void dispose() {
    _http.close();
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool authenticated = true,
  }) async {
    final uri = _buildUri(path, query);
    final headers = <String, String>{'Accept': 'application/json'};

    if (body != null) {
      headers['Content-Type'] = 'application/json';
    }

    if (authenticated) {
      final token = await _tokenStorage.readToken();

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    http.Response response;

    try {
      response = await _dispatch(method, uri, headers, body).timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        'Waktu koneksi ke server habis. Periksa koneksi atau base URL API.',
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        'Tidak dapat terhubung ke server. Periksa apakah backend berjalan '
        'dan base URL API sudah benar. (${error.message})',
      );
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('Respons server tidak dapat dibaca.');
    } catch (error) {
      throw ApiException('Terjadi kesalahan saat menghubungi server: $error');
    }

    return await _handleResponse(
  response,
  authenticated: authenticated,
);
  }

  Future<http.Response> _dispatch(
    String method,
    Uri uri,
    Map<String, String> headers,
    Object? body,
  ) {
    final encodedBody = body == null ? null : jsonEncode(body);

    switch (method) {
      case 'GET':
        return _http.get(uri, headers: headers);
      case 'POST':
        return _http.post(uri, headers: headers, body: encodedBody);
      case 'PUT':
        return _http.put(uri, headers: headers, body: encodedBody);
      case 'DELETE':
        return _http.delete(uri, headers: headers, body: encodedBody);
      default:
        throw ApiException('Metode HTTP tidak didukung: $method');
    }
  }

  Uri _buildUri(String path, Map<String, dynamic>? query) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('${ApiConfig.apiBaseUrl}$normalizedPath');

    if (query == null || query.isEmpty) return uri;

    return uri.replace(
      queryParameters: query.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }


  Future<dynamic> _sendMultipart(
    String path, {
    required Map<String, String> fields,
    required Map<String, Uint8List> files,
    required Map<String, String> filenames,
    required bool authenticated,
  }) async {
    final uri = _buildUri(path, null);

    final request = http.MultipartRequest('POST', uri);

    request.headers['Accept'] = 'application/json';

    if (authenticated) {
      final token = await _tokenStorage.readToken();

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }

    request.fields.addAll(fields);

        for (final entry in files.entries) {
      request.files.add(
        http.MultipartFile.fromBytes(
          entry.key,
          entry.value,
          filename: filenames[entry.key],
        ),
      );
    }

    try {
      final streamedResponse = await request.send().timeout(_timeout);

      final response = await http.Response.fromStream(
        streamedResponse,
      ).timeout(_timeout);

      return await _handleResponse(
        response,
        authenticated: authenticated,
      );
    } on TimeoutException {
      throw const ApiException(
        'Waktu koneksi ke server habis.',
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        'Tidak dapat terhubung ke server. (${error.message})',
      );
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiException(
        'Terjadi kesalahan saat upload produk: $error',
      );
    }
  }

  Future<dynamic> _handleResponse(
  http.Response response, {
  required bool authenticated,
}) async {
  try {
    return _decodeResponse(response);
  } on ApiException catch (error) {
    if (authenticated && error.isUnauthorized) {
      await handleUnauthorized(_tokenStorage);
    }

    rethrow;
  }
}

  dynamic _decodeResponse(http.Response response) {
    final rawBody = response.body;
    dynamic decoded;

    if (rawBody.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(rawBody);
      } on FormatException {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          throw ApiException(
            'Respons server bukan JSON yang valid.',
            statusCode: response.statusCode,
          );
        }
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    var message = 'Permintaan gagal (HTTP ${response.statusCode}).';
    var errors = <String, dynamic>{};

    if (decoded is Map) {
      final payload = Map<String, dynamic>.from(decoded);

      if (payload['message'] is String &&
          (payload['message'] as String).trim().isNotEmpty) {
        message = (payload['message'] as String).trim();
      }

      // if (payload['errors'] is Map) {
      //   errors = Map<String, dynamic>.from(payload['errors'] as Map);
      // }
      if (payload['errors'] is Map) {
          errors = Map<String, dynamic>.from(payload['errors'] as Map);
        } else if (response.statusCode == 422) {
          errors = payload;
        }
    }

    if (response.statusCode == 401 && message == 'Unauthenticated.') {
      message = 'Sesi login sudah berakhir. Silakan login kembali.';
    }

    throw ApiException(
      message,
      statusCode: response.statusCode,
      errors: errors,
    );
  }
}
