import 'package:flutter/material.dart';

import 'app_colors.dart';

ThemeData darkMode = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF241A14),
  colorScheme: const ColorScheme.dark(
    primary: AppColors.mustard,
    onPrimary: AppColors.brown,
    secondary: AppColors.terracotta,
    onSecondary: Colors.white,
    tertiary: AppColors.mustard,
    onTertiary: AppColors.brown,
    surface: Color(0xFF2E2118),
    onSurface: AppColors.cream,
    onSurfaceVariant: Color(0xFFC9B3A0),
    outline: Color(0xFF5A4638),
    outlineVariant: Color(0xFF4A392C),
    inversePrimary: AppColors.cream,
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF8F5635),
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
      foregroundColor: AppColors.mustard,
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF3A2A20),
    hintStyle: TextStyle(
      color: AppColors.cream.withValues(alpha: 0.55),
      fontSize: 14,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: const BorderSide(color: Color(0xFF5A4638), width: 1.5),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: const BorderSide(color: Color(0xFF5A4638), width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: const BorderSide(color: AppColors.mustard, width: 1.8),
    ),
  ),
  dividerTheme: const DividerThemeData(color: Color(0xFF5A4638), thickness: 1),
  textTheme: ThemeData.dark().textTheme.apply(
    bodyColor: AppColors.cream,
    displayColor: Colors.white,
  ),
);
