
import 'package:flutter/material.dart';

import '../models/food.dart';
import '../services/product_service.dart';
import '../themes/app_colors.dart';
import '../themes/theme_ext.dart';
import '../utils/formatters.dart';
import '../widgets/app_drawer.dart';

class _HomeFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _HomeFeature({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 27,
          color: AppColors.terracotta,
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: context.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: TextStyle(
                  color: context.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  final ProductService _productService = ProductService();

  List<Food> _products = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final products = await _productService.getProducts();

      if (!mounted) return;

      setState(() {
        // Mengambil maksimal 4 produk terbaru.
        // Mengikuti urutan data yang dikirim backend.
        _products = products.take(4).toList();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = 'Gagal mengambil produk.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProducts,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              // Header
              Builder(
                builder: (context) {
                  return Row(
                    children: [
                      Material(
                        color: AppColors.terracotta,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () =>
                              Scaffold.of(context).openDrawer(),
                          child: const Padding(
                            padding: EdgeInsets.all(11),
                            child: Icon(
                              Icons.menu_rounded,
                              color: Colors.white,
                              size: 27,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Kaciru Desu',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _isLoading ? null : _loadProducts,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.terracotta,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 25),

              // Informasi toko
             
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/waroenk.jpeg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: AppColors.terracotta,
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.black.withValues(alpha: 0.75),
                              Colors.black.withValues(alpha: 0.10),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'WELCOME TO',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Kaciru Desu!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Temukan makanan dan minuman favoritmu.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),


              const SizedBox(height: 28),

              // Judul produk
              Text(
                'Produk Terbaru',
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Lihat produk yang tersedia di toko kami.',
                style: TextStyle(
                  color: context.textMuted,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 18),

              // Loading
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )

              // Error
              else if (_error != null)
                _EmptyProductState(
                  icon: Icons.wifi_off_rounded,
                  message: _error!,
                  buttonText: 'Coba Lagi',
                  onPressed: _loadProducts,
                )

              // Produk kosong
              else if (_products.isEmpty)
                const _EmptyProductState(
                  icon: Icons.inventory_2_outlined,
                  message: 'Belum ada produk tersedia.',
                )

              // Daftar produk
             else
                SizedBox(
                  height: 235,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _products.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        width: 175,
                        child: _CustomerProductCard(
                          food: _products[index],
                        ),
                      );
                    },
                  ),
                ),

            const SizedBox(height: 30),

// Tentang toko
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.cardBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.storefront_rounded,
              color: AppColors.terracotta,
              size: 35,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tentang Kaciru Desu',
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Tempat untuk menemukan makanan dan '
                    'minuman favoritmu. Kami menyediakan '
                    'berbagai pilihan produk untuk kebutuhanmu.',
                    style: TextStyle(
                      color: context.textMuted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Informasi belanja
          Text(
            'Belanja Lebih Mudah',
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.cardBorder),
            ),
            child: const Column(
              children: [
                _HomeFeature(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Pilihan Produk',
                  description: 'Temukan berbagai produk yang tersedia.',
                ),
                SizedBox(height: 18),
                _HomeFeature(
                  icon: Icons.receipt_long_outlined,
                  title: 'Transaksi Praktis',
                  description: 'Nikmati proses transaksi yang mudah.',
                ),
                SizedBox(height: 18),
                _HomeFeature(
                  icon: Icons.history_rounded,
                  title: 'Riwayat Transaksi',
                  description: 'Lihat kembali transaksi yang pernah dilakukan.',
                ),
              ],
            ),
          ),
              
            ],
            
          ),
        ),
      ),
    );
  }
}


class _CustomerProductCard extends StatelessWidget {
  final Food food;

  const _CustomerProductCard({required this.food});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(17),
            ),
            child: Container(
              height: 115,
              width: double.infinity,
              color: AppColors.cream,
              child: food.imageUrl != null &&
                      food.imageUrl!.isNotEmpty
                  ? Image.network(
                  food.imageUrl!,
                  
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint('GAGAL LOAD GAMBAR: $error');
                    debugPrint('URL GAMBAR: ${food.imageUrl}');

                    return const Icon(
                      Icons.fastfood_rounded,
                      size: 40,
                      color: AppColors.terracotta,
                    );
                  },
                )
                  : const Icon(
                      Icons.fastfood_rounded,
                      size: 40,
                      color: AppColors.terracotta,
                    ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.namaMakanan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatRupiah(food.hargaMakanan),
                    style: const TextStyle(
                      color: AppColors.terracotta,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Icon(
                        food.stockMakanan > 0
                            ? Icons.check_circle_outline
                            : Icons.remove_circle_outline,
                        size: 14,
                        color: food.stockMakanan > 0
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        food.stockMakanan > 0
                            ? 'Tersedia'
                            : 'Stok habis',
                        style: TextStyle(
                          fontSize: 11,
                          color: food.stockMakanan > 0
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _EmptyProductState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? buttonText;
  final VoidCallback? onPressed;

  const _EmptyProductState({
    required this.icon,
    required this.message,
    this.buttonText,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: Column(
        children: [
          Icon(icon, size: 42, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.textMuted,
              fontSize: 13,
            ),
          ),
          if (buttonText != null) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: onPressed,
              child: Text(buttonText!),
            ),
          ],
        ],
      ),
    );
  }
}
