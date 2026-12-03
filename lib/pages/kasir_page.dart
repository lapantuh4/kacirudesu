  import 'package:flutter/material.dart';
  import 'package:kaciru_desu/models/food.dart';
  import 'package:kaciru_desu/widgets/app_drawer.dart';
  import 'package:kaciru_desu/widgets/brand_mark.dart';
  import 'package:kaciru_desu/widgets/cart_dialog.dart';
  import 'package:kaciru_desu/widgets/food_card_kasir.dart';

  import '../services/product_service.dart';
  import '../services/api_client.dart';
  import '../services/transaction_service.dart';
  import 'receipt_page.dart';


  import '../themes/app_colors.dart';
  import '../utils/formatters.dart';

  class KasirPage extends StatefulWidget {
    const KasirPage({super.key});

    @override
    State<KasirPage> createState() => _KasirPageState();
  }

  class _KasirPageState extends State<KasirPage> {
    final Map<Food, int> keranjang = {};
    String metodePembayaran = 'Cash';
    final ProductService _productService = ProductService();

      List<Food> daftarMakanan = [];
      bool isLoadingProduk = true;
      String? errorProduk;
      final TransactionService _transactionService = TransactionService();

      bool isLoadingBayar = false;

      @override
  void initState() {
    super.initState();
    ambilProduk();
  }

  Future<void> ambilProduk() async {
    setState(() {
      isLoadingProduk = true;
      errorProduk = null;
    });

    try {
      final hasil = await _productService.getProducts();

      if (!mounted) return;

      setState(() {
        daftarMakanan = hasil;
        isLoadingProduk = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorProduk = e.detailMessage;
        isLoadingProduk = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorProduk = 'Gagal mengambil produk.';
        isLoadingProduk = false;
      });
    }
  }
    void tampilkanKeranjang() {
      showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return CartDialog(
                keranjang: keranjang,
                totalHarga: totalHarga,
                onUbahJumlah: (food, perubahan, refresh) {
                  ubahJumlah(food, perubahan);
                  setDialogState(() {});
                },
                onHapus: (food, refresh) {
                  hapusDariKeranjang(food);
                  setDialogState(() {});
                },
              );
            },
          );
        },
      );
    }

    void ubahJumlah(Food food, int perubahan) {
      final jumlahSekarang = keranjang[food] ?? 0;
      final jumlahBaru = jumlahSekarang + perubahan;

      if (jumlahBaru <= 0) {
        setState(() {
          keranjang.remove(food);
        });
        return;
      }

      if (jumlahBaru > food.stockMakanan) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Jumlah melebihi stok!')));
        return;
      }

      setState(() {
        keranjang[food] = jumlahBaru;
      });
    }

    void hapusDariKeranjang(Food food) {
      setState(() {
        keranjang.remove(food);
      });
    }

    void tambahKeKeranjang(Food food) {
      final jumlahSekarang = keranjang[food] ?? 0;

      if (jumlahSekarang >= food.stockMakanan) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Jumlah melebihi stok yang tersedia!')),
          );
        return;
      }

      setState(() {
        keranjang[food] = jumlahSekarang + 1;
      });
    }

    int get totalHarga {
      return keranjang.entries.fold(
        0,
        (total, item) => total + (item.key.hargaMakanan * item.value),
      );
    }

    int get totalItem {
      return keranjang.values.fold(0, (total, jumlah) => total + jumlah);
    }

    void pilihProduk() {
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.cream,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (context, setSheetState) {
              return SafeArea(
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.66,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Tambah Produk',
                                style: TextStyle(
                                  color: AppColors.brown,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: AppColors.brown,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          itemCount: daftarMakanan.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final food = daftarMakanan[index];

                            return FoodCardKasir(
                              food: food,
                              jumlah: keranjang[food] ?? 0,
                              onTambah: () {
                                tambahKeKeranjang(food);
                                setSheetState(() {});
                              },
                              onKurang: () {
                                ubahJumlah(food, -1);
                                setSheetState(() {});
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    }

    
  Future<void> prosesPembayaran() async {
    if (isLoadingBayar || keranjang.isEmpty) return;

    // Pastikan semua produk memiliki ID dari database.
    if (keranjang.keys.any((food) => food.id == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ada produk yang belum memiliki ID database.'),
        ),
      );
      return;
    }

    final items = keranjang.entries.map((entry) {
      return {
        'product_id': entry.key.id!,
        'quantity': entry.value,
      };
    }).toList();

    setState(() => isLoadingBayar = true);

    try {
      final transaksi = await _transactionService.checkout(
        items: items,
        paymentMethod: metodePembayaran.toLowerCase(),
      );

      if (!mounted) return;

      setState(() {
        keranjang.clear();
      });

        setState(() {
          keranjang.clear();
        });

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReceiptPage(
              transaksi: transaksi,
            ),
          ),
        );
    } on ApiException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.detailMessage)),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoadingBayar = false);
      }
    }
  }

    Widget _buildSummary() {
      return Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
        decoration: const BoxDecoration(
          color: AppColors.terracotta,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            _SummaryRow(label: 'total item', value: '$totalItem'),
            const SizedBox(height: 4),
            _SummaryRow(label: 'total harga', value: formatRupiah(totalHarga)),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'metode pembayaran',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _PaymentChoice(
                    label: 'Cash',
                    selected: metodePembayaran == 'Cash',
                    onTap: () => setState(() => metodePembayaran = 'Cash'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PaymentChoice(
                    label: 'QRIS',
                    selected: metodePembayaran == 'QRIS',
                    onTap: () => setState(() => metodePembayaran = 'QRIS'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: keranjang.isEmpty || isLoadingBayar
                ? null
                : prosesPembayaran,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mustard,
                  foregroundColor: AppColors.brown,
                  disabledBackgroundColor: Colors.white24,
                  disabledForegroundColor: Colors.white54,
                ),
                child: isLoadingBayar
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Text('BAYAR'),
              ),
            ),
          ],
        ),
      );
    }

    @override
    Widget build(BuildContext context) {
      final itemTerpilih = keranjang.entries.toList();

      return Scaffold(
        backgroundColor: Colors.white,
        drawer: const AppDrawer(),
        appBar: AppBar(
          title: const Text('Transaksi'),
          actions: [
            IconButton(
              tooltip: 'Keranjang',
              onPressed: tampilkanKeranjang,
              icon: Badge(
                isLabelVisible: totalItem > 0,
                backgroundColor: AppColors.mustard,
                textColor: AppColors.brown,
                label: Text('$totalItem'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 14),
              const Center(child: BrandMark(size: 82)),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'produk yg dibeli',
                        style: TextStyle(
                          color: AppColors.brown,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${keranjang.length} jenis',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    if (itemTerpilih.isEmpty)
                      _AddProductTile(onTap: pilihProduk)
                    else ...[
                      for (final entry in itemTerpilih)
                        FoodCardKasir(
                          food: entry.key,
                          jumlah: entry.value,
                          onTambah: () => tambahKeKeranjang(entry.key),
                          onKurang: () => ubahJumlah(entry.key, -1),
                        ),
                      const SizedBox(height: 2),
                      _AddProductTile(onTap: pilihProduk),
                    ],
                  ],
                ),
              ),
              _buildSummary(),
            ],
          ),
        ),
      );
    }
  }

  class _SummaryRow extends StatelessWidget {
    final String label;
    final String value;

    const _SummaryRow({required this.label, required this.value});

    @override
    Widget build(BuildContext context) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
    }
  }

  class _PaymentChoice extends StatelessWidget {
    final String label;
    final bool selected;
    final VoidCallback onTap;

    const _PaymentChoice({
      required this.label,
      required this.selected,
      required this.onTap,
    });

    @override
    Widget build(BuildContext context) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white70),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? AppColors.brown : Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }
  }

  class _AddProductTile extends StatelessWidget {
    final VoidCallback onTap;

    const _AddProductTile({required this.onTap});

    @override
    Widget build(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: AppColors.brown,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, color: AppColors.mustard),
                  SizedBox(width: 8),
                  Text(
                    'tambah produk',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }
