import 'package:flutter_test/flutter_test.dart';
import 'package:kaciru_desu/services/api_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('ApiException mengekstrak pesan pertama dari errors', () {
    const error = ApiException(
      'Stok produk tidak mencukupi.',
      statusCode: 409,
      errors: {
        'items': ['Stok es teh tidak mencukupi (diminta 60, tersedia 58).'],
      },
    );

    expect(error.statusCode, 409);
    expect(error.isConflict, isTrue);
    expect(error.detailMessage, contains('Stok es teh'));
  });

  test('ApiException tanpa errors memakai pesan utama', () {
    const error = ApiException('Gagal', statusCode: 401);

    expect(error.isUnauthorized, isTrue);
    expect(error.isValidationError, isFalse);
    expect(error.detailMessage, 'Gagal');
  });

  test('toApiException menerjemahkan kredensial login yang salah', () {
    final error = toApiException(
      AuthException('Invalid login credentials'),
    );

    expect(error.message, 'Email atau password salah.');
  });

  test('toApiException menerjemahkan email yang belum dikonfirmasi', () {
    final error = toApiException(AuthException('Email not confirmed'));

    expect(error.message, 'Email belum dikonfirmasi.');
  });

  test('toApiException meneruskan ApiException apa adanya', () {
    const original = ApiException('Asli', statusCode: 422);

    expect(toApiException(original), same(original));
  });
}