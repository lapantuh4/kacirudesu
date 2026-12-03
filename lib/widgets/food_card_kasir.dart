import 'package:flutter/material.dart';

import '../models/food.dart';
import '../themes/app_colors.dart';
import '../themes/theme_ext.dart';
import '../utils/formatters.dart';
import '../widgets/product_image.dart';

class FoodCardKasir extends StatelessWidget {
  final Food food;
  final int jumlah;
  final VoidCallback onTambah;
  final VoidCallback onKurang;

  const FoodCardKasir({
    super.key,
    required this.food,
    required this.jumlah,
    required this.onTambah,
    required this.onKurang,
  });

  @override
  Widget build(BuildContext context) {
    final stokHabis = food.stockMakanan <= 0;
    final terpilih = jumlah > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: terpilih ? AppColors.terracotta : context.cardBorder,
          width: terpilih ? 1.6 : 1,
        ),
      ),
      child: Row(
        children: [
       Container(
        width: 64,
        height: 64,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ProductImage(
          imageUrl: food.imageUrl,
          backgroundColor: AppColors.cream,
          iconColor: stokHabis ? AppColors.muted : AppColors.terracotta,
        ),
      ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.namaMakanan,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(food.hargaMakanan),
                  style: const TextStyle(
                    color: AppColors.terracottaDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  stokHabis ? 'Stok habis' : 'Stok: ${food.stockMakanan}',
                  style: TextStyle(
                    color: context.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _QtyButton(
            icon: Icons.remove_rounded,
            onPressed: jumlah > 0 ? onKurang : null,
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$jumlah',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _QtyButton(
            icon: Icons.add_rounded,
            onPressed: stokHabis || jumlah >= food.stockMakanan
                ? null
                : onTambah,
            filled: true,
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;

  const _QtyButton({
    required this.icon,
    required this.onPressed,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 30,
      child: Material(
        color: filled ? AppColors.mustard : AppColors.cream,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Icon(
            icon,
            size: 18,
            color: onPressed == null
                ? AppColors.muted.withValues(alpha: 0.45)
                : AppColors.brown,
          ),
        ),
      ),
    );
  }
}
