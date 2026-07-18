// lib/services/theme_service.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service untuk mengelola tema aplikasi (terang/gelap/ikuti sistem).
class ThemeService {
  static const String _keyThemeMode = 'theme_mode';
  static const String _themeLight = 'light';
  static const String _themeDark = 'dark';
  static const String _themeSystem = 'system';

  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.system);

  /// Inisialisasi tema dari SharedPreferences.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString(_keyThemeMode) ?? _themeSystem;
    themeNotifier.value = _parseThemeMode(theme);
  }

  /// Get tema saat ini.
  static ThemeMode get currentTheme => themeNotifier.value;

  /// Get label tema saat ini.
  static String get currentThemeLabel {
    switch (themeNotifier.value) {
      case ThemeMode.light:
        return 'Terang';
      case ThemeMode.dark:
        return 'Gelap';
      case ThemeMode.system:
      default:
        return 'Ikuti Sistem';
    }
  }

  /// Set tema baru.
  static Future<void> setThemeMode(ThemeMode mode) async {
    themeNotifier.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeMode, _themeModeToString(mode));
  }

  /// Toggle antara light dan dark.
  static Future<void> toggleTheme() async {
    final newMode = themeNotifier.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(newMode);
  }

  // --- Helpers ---

  static ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case _themeLight:
        return ThemeMode.light;
      case _themeDark:
        return ThemeMode.dark;
      case _themeSystem:
      default:
        return ThemeMode.system;
    }
  }

  static String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return _themeLight;
      case ThemeMode.dark:
        return _themeDark;
      case ThemeMode.system:
      default:
        return _themeSystem;
    }
  }
}
