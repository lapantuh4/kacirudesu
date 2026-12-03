
import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../services/token_storage.dart';
import '../models/user.dart';
import '../themes/theme_ext.dart';
import '../utils/formatters.dart';

class ReceiptPage extends StatefulWidget {
  final Transaction transaksi;

  const ReceiptPage({
    super.key,
    required this.transaksi,
  });

  @override
  State<ReceiptPage> createState() => _ReceiptPageState();
}

class _ReceiptPageState extends State<ReceiptPage> {
  User? user;

  @override
  void initState() {
    super.initState();
    _ambilUser();
  }

  Future<void> _ambilUser() async {
    final data = await TokenStorage().readUser();

    if (!mounted) return;

    setState(() {
      user = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    final transaksi = widget.transaksi;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Struk Transaksi'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 64,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pembayaran Berhasil!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    transaksi.transactionCode,
                    style: TextStyle(
                      color: context.textMuted,
                    ),
                  ),

                  const Divider(height: 32),

                  _infoRow('Pelanggan', user?.name ?? 'Memuat...'),
                  _infoRow('Tanggal', transaksi.date?.toLocal().toString().substring(0, 16) ?? '-'),
                  _infoRow('Metode Pembayaran', transaksi.paymentMethod.toUpperCase()),

                  const Divider(height: 32),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Detail Pesanan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...transaksi.details.map((detail) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail.productName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${detail.quantity} x ${formatRupiah(detail.price.toInt())}',
                                  style: TextStyle(
                                    color: context.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatRupiah(detail.subtotal.toInt()),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const Divider(height: 24),

                  _infoRow('Total Item', '${transaksi.totalItem}'),
                  _infoRow(
                    'Total Pembayaran',
                    formatRupiah(transaksi.totalPrice.toInt()),
                    bold: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.add),
              label: const Text('Transaksi Baru'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: context.textMuted),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
