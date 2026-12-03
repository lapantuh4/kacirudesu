import 'json_parser.dart';

/// Statistik dari `GET /api/dashboard` (`data` pada respons).
class DashboardStats {
  final int totalStock;

  /// `null` selama tabel products belum punya harga modal.
  final double? totalProfit;

  final String? profitNote;
  final int totalTransactions;

  /// Dikirim Laravel sebagai string desimal, contoh `"350000.00"`.
  final double totalSales;

  final DateTime? generatedAt;

  const DashboardStats({
    required this.totalStock,
    required this.totalProfit,
    required this.profitNote,
    required this.totalTransactions,
    required this.totalSales,
    required this.generatedAt,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalStock: parseJsonInt(json['total_stock']),
      totalProfit: json['total_profit'] == null
          ? null
          : parseJsonDouble(json['total_profit']),
      profitNote: json['profit_note']?.toString(),
      totalTransactions: parseJsonInt(json['total_transactions']),
      totalSales: parseJsonDouble(json['total_sales']),
      generatedAt: parseJsonDate(json['generated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'total_stock': totalStock,
    'total_profit': totalProfit,
    'profit_note': profitNote,
    'total_transactions': totalTransactions,
    'total_sales': totalSales,
    'generated_at': generatedAt?.toIso8601String(),
  };
}
