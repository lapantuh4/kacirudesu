import 'package:flutter/foundation.dart';

/// Konfigurasi alamat backend Laravel.
///
/// Nilai default:
/// - Android emulator: `http://10.0.2.2:8000` (localhost mesin host)
/// - Windows, web, iOS simulator, dan platform lain: `http://127.0.0.1:8000`
///
/// Untuk ngrok atau perangkat fisik, timpa lewat `--dart-define`:
/// ```
/// flutter run --dart-define=API_BASE_URL=https://xxxx-xx-xx.ngrok-free.app
/// ```
/// Boleh mengirim host saja atau host beserta `/api`; keduanya dinormalisasi.
class ApiConfig {
  ApiConfig._();

    static const String _override = String.fromEnvironment(
      'https://fading-situated-sermon.ngrok-free.dev',
      defaultValue: '',
    );

  /// Akar URL backend, tanpa akhiran `/api`.
  static String get baseUrl {
    if (_override.trim().isNotEmpty) {
      return _normalize(_override);
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  /// Akar seluruh endpoint API, sudah termasuk `/api`.
  static String get apiBaseUrl => '$baseUrl/api';

  static String _normalize(String raw) {
    var url = raw.trim();

    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }

    if (url.endsWith('/api')) {
      url = url.substring(0, url.length - 4);
    }

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }

    return url;
  }
}
