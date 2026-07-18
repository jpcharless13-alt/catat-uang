// lib/services/locale_service.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service untuk mengelola bahasa aplikasi (Indonesia/Inggris).
class LocaleService {
  static const String _keyLocale = 'app_locale';
  static const String _localeId = 'id';
  static const String _localeEn = 'en';

  static final ValueNotifier<Locale> localeNotifier =
      ValueNotifier(const Locale('id', 'ID'));

  /// Inisialisasi locale dari SharedPreferences.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final localeCode = prefs.getString(_keyLocale) ?? _localeId;
    localeNotifier.value = _parseLocale(localeCode);
  }

  /// Get locale saat ini.
  static Locale get currentLocale => localeNotifier.value;

  /// Get label locale saat ini.
  static String get currentLocaleLabel {
    return localeNotifier.value.languageCode == 'en' ? 'English' : 'Indonesia';
  }

  /// Set locale baru.
  static Future<void> setLocale(String languageCode) async {
    localeNotifier.value = _parseLocale(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLocale, languageCode);
  }

  /// Cek apakah locale saat ini adalah Indonesia.
  static bool get isIndonesian => localeNotifier.value.languageCode == 'id';

  /// Cek apakah locale saat ini adalah Inggris.
  static bool get isEnglish => localeNotifier.value.languageCode == 'en';

  // --- Helpers ---

  static Locale _parseLocale(String code) {
    switch (code) {
      case _localeEn:
        return const Locale('en', 'US');
      case _localeId:
      default:
        return const Locale('id', 'ID');
    }
  }
}
