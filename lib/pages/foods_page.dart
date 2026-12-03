
import 'package:flutter/material.dart';

import '../models/food.dart';
import '../services/product_service.dart';
import '../services/api_client.dart';
import '../themes/app_colors.dart';
import '../themes/theme_ext.dart';
import '../widgets/add_food_dialog.dart';
import '../widgets/app_drawer.dart';
import '../widgets/edit_food_dialog.dart';
import '../widgets/food_card_foods.dart';

class FoodsPage extends StatefulWidget {
  const FoodsPage({super.key});

  @override
  State<FoodsPage> createState() => _FoodsPageState();
}

class _FoodsPageState extends State<FoodsPage> {
  final ProductService _productService = ProductService();

  List<Food> daftarMakanan = [];
  String makananDicari = '';

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    ambilProduk();
  }

  Future<void> ambilProduk() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final hasil = await _productService.getProducts();

      if (!mounted) return;

      setState(() {
        daftarMakanan = hasil;
        isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.detailMessage;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Gagal mengambil produk dari server.';
        isLoading = false;
      });
    }
  }

void tambahMakanan() {
  showDialog(
    context: context,
    builder: (context) => AddFoodDialog(
      onSimpan: (nama, description, harga, hargaModal, stok, image) async {
        final produkBaru = await _productService.createProduct(
          title: nama,
          description: description,
          price: harga,
          capitalPrice: hargaModal,
          stock: stok,
          image: image,
        );

        if (!mounted) return;

        setState(() {
          daftarMakanan.insert(0, produkBaru);
        });

        ScaffoldMessenger.of(this.context).showSnackBar(
          const SnackBar(
            content: Text('Produk berhasil ditambahkan!'),
          ),
        );
      },
    ),
  );
}

  void editMakanan(Food food) {
  showDialog(
    context: context,
    builder: (dialogContext) => EditFoodDialog(
      food: food,
      onSimpan: (nama, description, harga, hargaModal, stok, image) async {
        if (food.id == null) {
          throw const ApiException('ID produk tidak ditemukan.');
        }

        final produkUpdated = await _productService.updateProduct(
          id: food.id!,
          title: nama,
          description: description,
          price: harga,
          capitalPrice: hargaModal,
          stock: stok,
          image: image,
        );

        if (!mounted) return;

        setState(() {
          final index = daftarMakanan.indexWhere(
            (item) => item.id == food.id,
          );

          if (index != -1) {
            daftarMakanan[index] = produkUpdated;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produk berhasil diperbarui!'),
          ),
        );
      },
    ),
  );
}

Future<void> hapusMakanan(Food food) async {
  if (food.id == null) return;

      final konfirmasi = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Hapus Produk'),
          content: Text(
            'Yakin ingin menghapus ${food.namaMakanan}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        ),
      );

      if (konfirmasi != true) return;

      try {
        await _productService.deleteProduct(food.id!);

        if (!mounted) return;

        setState(() {
          daftarMakanan.removeWhere((item) => item.id == food.id);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk berhasil dihapus')),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus produk: $e')),
        );
      }
    }

  @override
  Widget build(BuildContext context) {
    final makananDifilter = daftarMakanan.where((food) {
      return food.namaMakanan.toLowerCase().contains(
        makananDicari.toLowerCase(),
      );
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Kelola Produk'),
        actions: [
          IconButton(
            onPressed: ambilProduk,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'pencarian',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: context.textMuted,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    makananDicari = value;
                  });
                },
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(errorMessage!),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: ambilProduk,
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        )
                      : makananDifilter.isEmpty
                          ? Center(
                              child: Text(
                                'Produk tidak ditemukan.',
                                style: TextStyle(color: context.textMuted),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16, 6, 16, 8,
                              ),
                              itemCount: makananDifilter.length,
                              itemBuilder: (context, index) {
                                final food = makananDifilter[index];

                                return FoodCardFoods(
                                  food: food,
                                  hapusMakanan: () => hapusMakanan(food),
                                  editMakanan: () => editMakanan(food),
                                );
                              },
                            ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: tambahMakanan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mustard,
                    foregroundColor: AppColors.brown,
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('tambah produk'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
