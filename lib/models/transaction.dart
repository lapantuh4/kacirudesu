import 'json_parser.dart';
import 'transaction_detail.dart';

/// Transaksi dari `GET /api/transactions`, `GET /api/transactions/{id}`,
/// dan `POST /api/transactions`.
class Transaction {
  final int id;
  final String transactionCode;
  final int userId;
  final int totalItem;

  /// Dikirim Laravel sebagai string desimal, contoh `"35000.00"`.
  final double totalPrice;

  final String paymentMethod;
  final String paymentStatus;
  final String transactionStatus;
  final DateTime? date;
  final List<TransactionDetail> details;

  const Transaction({
    required this.id,
    required this.transactionCode,
    required this.userId,
    required this.totalItem,
    required this.totalPrice,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.transactionStatus,
    required this.date,
    required this.details,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['transaction_details'];

    return Transaction(
      id: parseJsonInt(json['id']),
      transactionCode: (json['transaction_code'] ?? '').toString(),
      userId: parseJsonInt(json['user_id']),
      totalItem: parseJsonInt(json['total_item']),
      totalPrice: parseJsonDouble(json['total_price']),
      paymentMethod: (json['payment_method'] ?? '').toString(),
      paymentStatus: (json['payment_status'] ?? '').toString(),
      transactionStatus: (json['transaction_status'] ?? '').toString(),
      date: parseJsonDate(json['date'] ?? json['created_at']),
      details: rawDetails is List
          ? rawDetails
                .whereType<Map>()
                .map(
                  (detail) => TransactionDetail.fromJson(
                    Map<String, dynamic>.from(detail),
                  ),
                )
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'transaction_code': transactionCode,
    'user_id': userId,
    'total_item': totalItem,
    'total_price': totalPrice,
    'payment_method': paymentMethod,
    'payment_status': paymentStatus,
    'transaction_status': transactionStatus,
    'date': date?.toIso8601String(),
    'transaction_details': details.map((detail) => detail.toJson()).toList(),
  };
}
