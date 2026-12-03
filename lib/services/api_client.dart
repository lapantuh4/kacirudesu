import 'package:supabase_flutter/supabase_flutter.dart';

/// Error terstruktur untuk seluruh lapisan service.
///
/// Halaman-halaman lama menangkap [ApiException] dan menampilkan
/// [detailMessage], jadi tipe ini dipertahankan agar UI tidak perlu berubah.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic> errors;

  const ApiException(this.message, {this.statusCode, this.errors = const {}});

  bool get isUnauthorized => statusCode == 401;
  bool get isValidationError => statusCode == 422;
  bool get isConflict => statusCode == 409;

  /// Pesan pertama dari `errors`, jika ada; kalau tidak, pesan utama.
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

/// Mengubah error Supabase menjadi [ApiException] dengan pesan yang ramah.
ApiException toApiException(Object error) {
  if (error is ApiException) return error;

  if (error is PostgrestException) {
    return ApiException(
      _friendlyDatabase(error.message),
      statusCode: int.tryParse(error.code ?? ''),
    );
  }

  if (error is AuthException) {
    return ApiException(
      _friendlyAuth(error.message),
      statusCode: int.tryParse(error.statusCode ?? ''),
    );
  }

  if (error is StorageException) {
    return ApiException(
      _friendlyStorage(error.message, error.error),
      statusCode: int.tryParse(error.statusCode ?? ''),
    );
  }

  return ApiException(error.toString());
}

String _friendlyDatabase(String message) {
  final text = message.trim();
  final lower = text.toLowerCase();

  if (lower.contains('sudah terdaftar') ||
      lower.contains('already registered') ||
      lower.contains('duplicate key')) {
    return 'Email sudah terdaftar.';
  }

  if (lower.contains('sesi login tidak valid') ||
      lower.contains('jwt') ||
      lower.contains('not authenticated')) {
    return 'Sesi login sudah berakhir. Silakan login kembali.';
  }

  // Pesan dari RPC checkout/dashboard sudah ramah (Bahasa Indonesia).
  if (lower.contains('stok') ||
      lower.contains('akses ditolak') ||
      lower.contains('keranjang kosong') ||
      lower.contains('tidak ditemukan') ||
      lower.contains('tidak valid')) {
    return text;
  }

  return text.replaceFirst(RegExp(r'^PostgrestException[^:]*:\s*'), '');
}

String _friendlyAuth(String message) {
  final lower = message.toLowerCase();

  if (lower.contains('invalid login credentials')) {
    return 'Email atau password salah.';
  }
  if (lower.contains('email not confirmed')) {
    return 'Email belum dikonfirmasi.';
  }
  if (lower.contains('user already registered')) {
    return 'Email sudah terdaftar.';
  }
  if (lower.contains('password should be at least')) {
    return 'Password terlalu pendek.';
  }
  if (lower.contains('invalid email') || lower.contains('unable to validate email')) {
    return 'Format email tidak valid.';
  }
  if (lower.contains('rate limit')) {
    return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
  }

  return message;
}

String _friendlyStorage(String message, String? error) {
  final lower = '$message ${error ?? ''}'.toLowerCase();

  if (lower.contains('row-level security') || lower.contains('unauthorized')) {
    return 'Tidak punya izin mengunggah gambar.';
  }

  return message;
}
