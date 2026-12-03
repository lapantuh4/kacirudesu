import 'package:flutter/material.dart';

import '../models/food.dart';
import '../themes/app_colors.dart';
import '../themes/theme_ext.dart';
import '../utils/formatters.dart';

class CartDialog extends StatelessWidget {
  final Map<Food, int> keranjang;
  final int totalHarga;
  final void Function(Food food, int perubahan, VoidCallback refresh)
  onUbahJumlah;
  final void Function(Food food, VoidCallback refresh) onHapus;

  const CartDialog({
    super.key,
    required this.keranjang,
    required this.totalHarga,
    required this.onUbahJumlah,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final totalItem = keranjang.values.fold(0, (total, jumlah) => total + jumlah);

    return AlertDialog(
      backgroundColor: context.cardColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Keranjang Belanja',
        style: TextStyle(
          color: context.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: keranjang.isEmpty
            ? const Text('Keranjang masih kosong.')
            : ListView.separated(
                shrinkWrap: true,
                itemCount: keranjang.length,
                separatorBuilder: (_, _) => const Divider(height: 12),
                itemBuilder: (context, index) {
                  final entry = keranjang.entries.elementAt(index);
                  final food = entry.key;
                  final jumlah = entry.value;
                  final subtotal = food.hargaMakanan * jumlah;

                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              food.namaMakanan,
                              style: TextStyle(
                                color: context.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              formatRupiah(subtotal),
                              style: TextStyle(
                                color: context.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          onUbahJumlah(food, -1, () {});
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                        color: AppColors.terracotta,
                        visualDensity: VisualDensity.compact,
                      ),
                      Text(
                        '$jumlah',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          onUbahJumlah(food, 1, () {});
                        },
                        icon: const Icon(Icons.add_circle_outline),
                        color: AppColors.terracotta,
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton(
                        onPressed: () {
                          onHapus(food, () {});
                        },
                        icon: const Icon(Icons.delete_outline),
                        color: Colors.red,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  );
                },
              ),
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$totalItem item',
              style: TextStyle(color: context.textMuted, fontSize: 12),
            ),
            Text(
              formatRupiah(totalHarga),
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ],
    );
  }
}
