
import 'api_client.dart';
import '../models/transaction.dart';

class TransactionService {
  TransactionService({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<Transaction> checkout({
    required List<Map<String, dynamic>> items,
    required String paymentMethod,
  }) async {
    final response = await _api.post(
      '/transactions',
      body: {
        'items': items,
        'payment_method': paymentMethod.toLowerCase(),
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw const ApiException(
        'Respons transaksi tidak valid.',
      );
    }

    return Transaction.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }
  Future<List<Transaction>> getHistory() async {
  final response = await _api.get('/transactions');

  if (response is! Map || response['data'] is! List) {
    throw const ApiException('Respons histori transaksi tidak valid.');
  }

  final data = response['data'] as List;

  return data
      .map(
        (item) => Transaction.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
      .toList();
}
}
