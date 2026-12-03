/// Pembantu parsing nilai JSON dari Laravel.
///
/// Laravel mengirim angka dalam bentuk campuran:
/// - `products.price` / `products.stock` berupa integer
/// - `transactions.total_price` / `subtotal` berupa string desimal ("35000.00")
double parseJsonDouble(dynamic value, {double fallback = 0}) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();

  final text = value.toString().trim();
  if (text.isEmpty) return fallback;

  return double.tryParse(text) ?? fallback;
}

int parseJsonInt(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();

  final text = value.toString().trim();
  if (text.isEmpty) return fallback;

  return int.tryParse(text) ?? double.tryParse(text)?.toInt() ?? fallback;
}

DateTime? parseJsonDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value.toLocal();

  final text = value.toString().trim();
  if (text.isEmpty) return null;

  return DateTime.tryParse(text)?.toLocal();
}
