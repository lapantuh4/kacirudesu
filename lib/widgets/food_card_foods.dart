import 'package:flutter/material.dart';

import '../models/food.dart';
import '../themes/app_colors.dart';
import '../themes/theme_ext.dart';
import '../utils/formatters.dart';
import '../widgets/product_image.dart';

class FoodCardFoods extends StatelessWidget {
  final VoidCallback? hapusMakanan;
  final VoidCallback? editMakanan;
  final Food food;

  const FoodCardFoods({
    super.key,
    required this.food,
    required this.hapusMakanan,
    required this.editMakanan,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
          height: 138,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.cream,
                AppColors.mustard.withValues(alpha: 0.18),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: ProductImage(
            imageUrl: food.imageUrl,
            backgroundColor: AppColors.cream,
            iconColor: AppColors.terracotta.withValues(alpha: 0.75),
            iconSize: 58,
          ),
        ),
          Container(
            color: AppColors.terracotta,
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.namaMakanan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 12,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            formatRupiah(food.hargaMakanan),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'stok:${food.stockMakanan}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: editMakanan,
                  tooltip: 'Edit produk',
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.mustard,
                  ),
                ),
                IconButton(
                  onPressed: hapusMakanan,
                  tooltip: 'Hapus produk',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
