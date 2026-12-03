import 'package:flutter/material.dart';

/// Warna semantik yang otomatis mengikuti tema terang/gelap.
///
/// Gunakan getter ini alih-alih warna hardcoded seperti `Colors.white`,
/// `AppColors.cream`, atau `AppColors.brown` agar teks selalu kontras
/// dengan latarnya di kedua mode.
extension AppThemeContext on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Latar halaman (cream di mode terang, coklat gelap di mode gelap).
  Color get pageBackground => Theme.of(this).scaffoldBackgroundColor;

  /// Latar kartu/dialog/sheet.
  Color get cardColor => colorScheme.surface;

  /// Garis tepi kartu yang halus.
  Color get cardBorder => colorScheme.outlineVariant;

  /// Warna teks utama.
  Color get textPrimary => colorScheme.onSurface;

  /// Warna teks sekunder/keterangan.
  Color get textMuted => colorScheme.onSurfaceVariant;
}