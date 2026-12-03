import 'package:flutter/material.dart';

import 'app_colors.dart';

ThemeData lightMode = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColors.cream,
  colorScheme: const ColorScheme.light(
    primary: AppColors.brown,
    onPrimary: Colors.white,
    secondary: AppColors.terracotta,
    onSecondary: Colors.white,
    tertiary: AppColors.mustard,
    onTertiary: AppColors.brown,
    surface: Colors.white,
    onSurface: AppColors.brown,
    onSurfaceVariant: AppColors.muted,
    outline: AppColors.fieldBorder,
    outlineVariant: AppColors.line,
    inversePrimary: AppColors.brown,
    error: Color(0xFFB3261E),
    onError: Colors.white,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.terracotta,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 21,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.2,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.terracotta,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.terracottaDark,
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    hintStyle: TextStyle(
      color: AppColors.muted.withValues(alpha: 0.75),
      fontSize: 14,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: const BorderSide(color: AppColors.fieldBorder, width: 1.5),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: const BorderSide(color: AppColors.fieldBorder, width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: const BorderSide(color: AppColors.terracotta, width: 1.8),
    ),
  ),
  dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1),
  textTheme: ThemeData.light().textTheme.apply(
    bodyColor: AppColors.brown,
    displayColor: AppColors.brown,
  ),
);
