import 'json_parser.dart';

/// Satu baris item pada `transaction_details` dari API Laravel.
class TransactionDetail {
  final int id;
  final int transactionId;
  final int? productId;
  final String productName;
  final double price;
  final int quantity;
  final double subtotal;
  final DateTime? createdAt;

  const TransactionDetail({
    required this.id,
    required this.transactionId,
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.subtotal,
    required this.createdAt,
  });

  factory TransactionDetail.fromJson(Map<String, dynamic> json) {
    return TransactionDetail(
      id: parseJsonInt(json['id']),
      transactionId: parseJsonInt(json['transaction_id']),
      productId: json['product_id'] == null
          ? null
          : parseJsonInt(json['product_id']),
      productName: (json['product_name'] ?? '').toString(),
      price: parseJsonDouble(json['price']),
      quantity: parseJsonInt(json['quantity']),
      subtotal: parseJsonDouble(json['subtotal']),
      createdAt: parseJsonDate(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'transaction_id': transactionId,
    'product_id': productId,
    'product_name': productName,
    'price': price,
    'quantity': quantity,
    'subtotal': subtotal,
    'created_at': createdAt?.toIso8601String(),
  };
}
