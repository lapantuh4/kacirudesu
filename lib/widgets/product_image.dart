
import 'package:flutter/material.dart';

import '../utils/product_image_url.dart';

class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final Color backgroundColor;
  final Color iconColor;
  final double iconSize;

  const ProductImage({
    super.key,
    required this.imageUrl,
    required this.backgroundColor,
    required this.iconColor,
    this.iconSize = 30,
  });

  Widget _fallback() {
    return Container(
      color: backgroundColor,
      alignment: Alignment.center,
      child: Icon(
        Icons.fastfood_rounded,
        color: iconColor,
        size: iconSize,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = resolveProductImageUrl(imageUrl);

    if (url == null) return _fallback();

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _fallback();
      },
      errorBuilder: (context, error, stackTrace) {
        return _fallback();
      },
    );
  }
}
