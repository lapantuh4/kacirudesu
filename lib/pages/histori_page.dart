
import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../services/transaction_service.dart';
import '../services/api_client.dart';
import '../themes/app_colors.dart';
import '../themes/theme_ext.dart';
import '../utils/formatters.dart';
import '../widgets/app_drawer.dart';

class HistoriPage extends StatefulWidget {
  const HistoriPage({super.key});

  @override
  State<HistoriPage> createState() => _HistoriPageState();
}

class _HistoriPageState extends State<HistoriPage> {
  final TransactionService _transactionService = TransactionService();

  List<Transaction> _items = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ambilHistori();
  }

  Future<void> _ambilHistori() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _transactionService.getHistory();

      if (!mounted) return;

      setState(() {
        _items = data;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.detailMessage;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Gagal mengambil histori transaksi.';
        _isLoading = false;
      });
    }
  }

  String _formatTanggal(DateTime? date) {
    if (date == null) return 'Tanggal tidak tersedia';

    const hari = [
      'Senin', 'Selasa', 'Rabu', 'Kamis',
      'Jumat', 'Sabtu', 'Minggu',
    ];

    const bulan = [
      'Januari', 'Februari', 'Maret', 'April',
      'Mei', 'Juni', 'Juli', 'Agustus',
      'September', 'Oktober', 'November', 'Desember',
    ];

    return '${hari[date.weekday - 1]}, '
        '${date.day} ${bulan[date.month - 1]} ${date.year}';
  }

  String _statusTransaksi(Transaction item) {
    final status = item.transactionStatus.toLowerCase();
    final payment = item.paymentStatus.toLowerCase();

    if (status.contains('cancel') || status.contains('batal')) {
      return 'Dibatalkan';
    }

    if (payment == 'pending' || status == 'pending') {
      return 'Menunggu';
    }

    if (payment == 'paid' ||
        status == 'completed' ||
        status == 'success') {
      return 'Berhasil';
    }

    return item.transactionStatus;
  }

  void _showDetail(BuildContext context, Transaction item) {
    final status = _statusTransaksi(item);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: dialogContext.cardColor,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            item.transactionCode,
            style: TextStyle(
              color: dialogContext.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_formatTanggal(item.date)),
                const SizedBox(height: 8),
                Text('Status: $status'),
                Text('Pembayaran: ${item.paymentMethod.toUpperCase()}'),
                const Divider(height: 24),

                Text(
                  'Detail Produk',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: dialogContext.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                ...item.details.map((detail) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          detail.productName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${detail.quantity} x ${formatRupiah(detail.price.toInt())}',
                          style: TextStyle(
                            color: dialogContext.textMuted,
                            fontSize: 12,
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
                Text(
                  'Total: ${formatRupiah(item.totalPrice.toInt())}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Histori Transaksi'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _ambilHistori,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 40,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _ambilHistori,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _ambilHistori,
                    child: _items.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 200),
                              Center(
                                child: Text(
                                  'Belum ada transaksi.',
                                  style: TextStyle(color: context.textMuted),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(
                              top: 8,
                              bottom: 24,
                            ),
                            itemCount: _items.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              final status = _statusTransaksi(item);
                              final berhasil = status == 'Berhasil';

                              return InkWell(
                                onTap: () => _showDetail(context, item),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20, 18, 16, 18,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _formatTanggal(item.date),
                                              style: TextStyle(
                                                color: context.textPrimary,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 7),
                                            Wrap(
                                              spacing: 12,
                                              runSpacing: 4,
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              children: [
                                                Text(
                                                  'id transaksi : ${item.transactionCode}',
                                                  style: TextStyle(
                                                    color: context.textMuted,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                Text(
                                                  status,
                                                  style: TextStyle(
                                                    color: berhasil
                                                        ? AppColors.success
                                                        : status == 'Menunggu'
                                                            ? AppColors.mustard
                                                            : Colors.red,
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.w800,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: AppColors.terracotta,
                                        size: 30,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
      ),
    );
  }
}
