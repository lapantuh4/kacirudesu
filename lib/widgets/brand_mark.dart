import 'package:flutter/material.dart';

/// Logo brand yang diambil dari asset splash yang sudah tersedia.
///
/// Asset aslinya berbentuk potret penuh. Dengan `ClipOval` dan `BoxFit.cover`
/// hanya bagian logo yang ditampilkan, tanpa membuat file asset baru.
class BrandMark extends StatelessWidget {
  final double size;

  const BrandMark({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.asset(
        'assets/splash.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.2),
        semanticLabel: 'Logo Kaciru Desu',
      ),
    );
  }
}
