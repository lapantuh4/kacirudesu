import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../themes/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_drawer.dart';


class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ApiClient _api = ApiClient();
  List<dynamic> latestTransactions = [];
  bool _isLoadingDashboard = true;
  String? _dashboardError;
  int totalProducts = 0;
  int totalStock = 0;
  double? totalProfit;
  int totalTransactions = 0;
  double totalSales = 0;

  @override
  void initState() {
    super.initState();
    ambilDashboard();
  }

  Future<void> ambilDashboard() async {
    setState(() {
      _isLoadingDashboard = true;
      _dashboardError = null;
    });

    try {
      final response = await _api.get('/dashboard');

      if (response is! Map || response['data'] is! Map) {
        throw const ApiException('Respons dashboard tidak valid.');
      }

      final data = Map<String, dynamic>.from(response['data']);
      totalProducts =
    int.tryParse(data['total_products'].toString()) ?? 0;
    latestTransactions = data['latest_transactions'] ?? [];

      if (!mounted) return;

      setState(() {
        totalStock = int.tryParse(data['total_stock'].toString()) ?? 0;

        totalProfit = data['total_profit'] == null
            ? null
            : double.tryParse(data['total_profit'].toString());

        totalTransactions =
            int.tryParse(data['total_transactions'].toString()) ?? 0;

        totalSales = double.tryParse(data['total_sales'].toString()) ?? 0;

        _isLoadingDashboard = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _dashboardError = error.detailMessage;
        _isLoadingDashboard = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _dashboardError = 'Gagal mengambil statistik dashboard.';
        _isLoadingDashboard = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Builder(
              builder: (context) {
                return Row(
                  children: [
                    Material(
                      color: AppColors.terracotta,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Scaffold.of(context).openDrawer(),
                        child: const Padding(
                          padding: EdgeInsets.all(11),
                          child: Icon(
                            Icons.menu_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _isLoadingDashboard ? null : ambilDashboard,
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.terracotta,
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 12),

            const Text(
              'Dashboard',
              style: TextStyle(
                color: AppColors.brown,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),

            const SizedBox(height: 20),

                      
          _SalesSummaryCard(
            isLoading: _isLoadingDashboard,
            totalStock: totalStock,
            totalProducts: totalProducts,
            totalTransactions: totalTransactions,
            totalSales: totalSales,
            totalProfit: totalProfit,
          ),


            const SizedBox(height: 24),

              const Text(
                'Transaksi Terbaru',
                style: TextStyle(
                  color: AppColors.brown,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 12),

              if (_isLoadingDashboard)
                const Center(child: CircularProgressIndicator())
              else if (latestTransactions.isEmpty)
                const Text('Belum ada transaksi.')
              else
                ...latestTransactions.map((transaction) {
                  final data = Map<String, dynamic>.from(transaction);

                  return Card(
                    color: Colors.white,
                    elevation: 1,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.terracotta,
                        child: Icon(
                          Icons.receipt_long,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        data['transaction_code'] ?? '-',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.orange
                        ),
                      ),
                      subtitle: Text(
                        '${data['user']?['name'] ?? '-'} • ${data['payment_method'] ?? '-'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.brown,
                        ),
                      ),
                      
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          formatRupiah(
                            (double.tryParse(
                              data['total_price'].toString(),
                            ) ?? 0).round(),
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.terracotta,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Builder(
                          builder: (context) {
                            final status = (data['payment_status'] ?? 'unknown')
                                .toString()
                                .toUpperCase();

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: status == 'PAID'
                                    ? Colors.green.shade50
                                    : Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Status: $status',
                                style: TextStyle(
                                  color: status == 'PAID'
                                      ? Colors.green.shade700
                                      : Colors.orange.shade800,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    ),
                  );
                }),

            if (_dashboardError != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _dashboardError!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                    TextButton(
                      onPressed: ambilDashboard,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
          ],

        ),
      ),
    );
  }
}


class _SalesSummaryCard extends StatelessWidget {
  final bool isLoading;
  final int totalStock;
  final int totalProducts;
  final int totalTransactions;
  final double totalSales;
  final double? totalProfit;

  const _SalesSummaryCard({
    required this.isLoading,
    required this.totalStock,
    required this.totalProducts,
    required this.totalTransactions,
    required this.totalSales,
    required this.totalProfit,
  });

  @override
  Widget build(BuildContext context) {
    String rupiah(double? value) {
      if (isLoading) return '...';
      if (value == null) return 'Belum tersedia';
      return formatRupiah(value.round());
    }

    String number(int value) {
      return isLoading ? '...' : value.toString();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.terracotta,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                color: Colors.white,
                size: 26,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Ringkasan Penjualan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          const Text(
            'Statistik keseluruhan toko',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  title: 'Total Stock',
                  value: number(totalStock),
                  icon: Icons.inventory_2_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetric(
                  title: 'Total Produk',
                  value: number(totalProducts),
                  icon: Icons.shopping_bag_outlined,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  title: 'Total Transaksi',
                  value: number(totalTransactions),
                  icon: Icons.receipt_long_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetric(
                  title: 'Total Penjualan',
                  value: rupiah(totalSales),
                  icon: Icons.bar_chart_rounded,
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(color: Colors.white38),
          ),

          _SummaryMetric(
            title: 'Total Profit',
            value: rupiah(totalProfit),
            icon: Icons.savings_outlined,
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryMetric({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: Colors.white70,
              size: 17,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

