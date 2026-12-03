import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/transaction.dart';
import 'api_client.dart';

/// Transaksi lewat RPC database (atomik) + daftar riwayat.
class TransactionService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<Transaction> checkout({
    required List<Map<String, dynamic>> items,
    required String paymentMethod,
  }) async {
    try {
      final result = await _client.rpc(
        'checkout',
        params: {
          'p_items': items,
          'p_payment_method': paymentMethod.toLowerCase(),
        },
      );

      final data = _asMap(result);

      if (data == null) {
        throw const ApiException('Respons transaksi tidak valid.');
      }

      return Transaction.fromJson(data);
    } catch (error) {
      throw toApiException(error);
    }
  }

  Future<List<Transaction>> getHistory() async {
    try {
      final result = await _client.rpc(
        'transactions_list',
        params: {
          'p_limit': 100,
          'p_offset': 0,
        },
      );

      return _asList(result)
          .whereType<Map>()
          .map((item) => Transaction.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (error) {
      throw toApiException(error);
    }
  }

  Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);

    if (value is List && value.isNotEmpty && value.first is Map) {
      return Map<String, dynamic>.from(value.first as Map);
    }

    return null;
  }

  List<dynamic> _asList(dynamic value) {
    if (value is List) return value;
    if (value is Map) return [value];
    return const [];
  }
}
