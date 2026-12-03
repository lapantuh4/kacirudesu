import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengatur dan menyimpan pilihan tema aplikasi (terang/gelap/sistem).
///
/// Default-nya terang agar desain asli tetap tampil dan teks tidak pernah
/// jatuh di atas latar yang salah. Pilihan pengguna disimpan di
/// SharedPreferences sehingga tetap sama setelah aplikasi dibuka kembali.
class ThemeController {
  ThemeController._();

  static const String _storageKey = 'theme_mode';

  static final ValueNotifier<ThemeMode> mode =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_storageKey);

    mode.value = switch (stored) {
      'system' => ThemeMode.system,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.light,
    };
  }

  static Future<void> setMode(ThemeMode value) async {
    mode.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      switch (value) {
        ThemeMode.system => 'system',
        ThemeMode.dark => 'dark',
        ThemeMode.light => 'light',
      },
    );
  }
}