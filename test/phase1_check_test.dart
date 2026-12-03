import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaciru_desu/models/dashboard_stats.dart';
import 'package:kaciru_desu/models/food.dart';
import 'package:kaciru_desu/models/transaction.dart';
import 'package:kaciru_desu/models/user.dart';
import 'package:kaciru_desu/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('produk dari respons paginator Laravel ter-parse', () {
    final body =
        '{"success":true,"message":"List Data Products","data":{"current_page":1,'
        '"last_page":3,"per_page":5,"total":13,"data":[{"id":13,'
        '"image":"http://127.0.0.1:8000/storage/products/a.jpg","title":"es teh",'
        '"description":"ES TERUS","price":4000,"stock":58}]}}';

    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final paginator = decoded['data'] as Map<String, dynamic>;
    final products = (paginator['data'] as List)
        .map((e) => Food.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    expect(paginator['last_page'], 3);
    expect(products, hasLength(1));
    expect(products.first.id, 13);
    expect(products.first.namaMakanan, 'es teh');
    expect(products.first.hargaMakanan, 4000);
    expect(products.first.stockMakanan, 58);
  });

  test('user login ter-parse dan round-trip JSON', () {
    final user = User.fromJson({
      'id': 1,
      'name': 'Kasir',
      'email': 'kasir@example.test',
      'password': 'tidak-dipakai',
    });

    expect(user.id, 1);
    expect(user.name, 'Kasir');
    expect(user.email, 'kasir@example.test');
    expect(User.fromJson(user.toJson()).email, 'kasir@example.test');
  });

  test('transaksi dengan harga string dan detail ter-parse', () {
    final json = {
      'id': 7,
      'transaction_code': 'TRX-20261126-ABC123',
      'user_id': 1,
      'total_item': 3,
      'total_price': '35000.00',
      'payment_method': 'cash',
      'payment_status': 'paid',
      'transaction_status': 'completed',
      'date': '2026-11-26T12:00:00.000000Z',
      'transaction_details': [
        {
          'id': 1,
          'transaction_id': 7,
          'product_id': 13,
          'product_name': 'es teh',
          'price': '4000.00',
          'quantity': 2,
          'subtotal': '8000.00',
        },
      ],
    };

    final transaction = Transaction.fromJson(json);

    expect(transaction.totalPrice, 35000);
    expect(transaction.totalItem, 3);
    expect(transaction.paymentMethod, 'cash');
    expect(transaction.details, hasLength(1));
    expect(transaction.details.first.productName, 'es teh');
    expect(transaction.details.first.quantity, 2);
    expect(transaction.details.first.subtotal, 8000);
  });

  test('transaksi tanpa relasi detail tetap aman', () {
    final transaction = Transaction.fromJson({
      'id': 8,
      'transaction_code': 'TRX-20261126-XYZ789',
      'user_id': 1,
      'total_item': 1,
      'total_price': '4000.00',
      'payment_method': 'qris',
      'payment_status': 'paid',
      'transaction_status': 'completed',
    });

    expect(transaction.details, isEmpty);
    expect(transaction.date, isNull);
  });

  test('dashboard dengan total_profit null ter-parse', () {
    final stats = DashboardStats.fromJson({
      'total_stock': 71,
      'total_profit': null,
      'profit_note': 'Total profit belum dapat dihitung.',
      'total_transactions': 5,
      'total_sales': '350000.00',
      'generated_at': '2026-11-26T12:00:00+07:00',
    });

    expect(stats.totalStock, 71);
    expect(stats.totalProfit, isNull);
    expect(stats.totalTransactions, 5);
    expect(stats.totalSales, 350000);
    expect(stats.generatedAt, isNotNull);
  });

  test('token dan user tersimpan serta terhapus', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = TokenStorage();
    const user = User(id: 1, name: 'Kasir', email: 'kasir@example.test');

    expect(await storage.hasSession(), isFalse);

    await storage.saveSession(token: '1|abc123', user: user);

    expect(await storage.readToken(), '1|abc123');
    expect((await storage.readUser())?.name, 'Kasir');
    expect(await storage.hasSession(), isTrue);

    await storage.clear();

    expect(await storage.readToken(), isNull);
    expect(await storage.readUser(), isNull);
    expect(await storage.hasSession(), isFalse);
  });
}
