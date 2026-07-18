// lib/utils/error_handler.dart

import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Global error handler — tangkap semua error di aplikasi.
class ErrorHandler {
  static bool _initialized = false;

  /// Inisialisasi global error handler.
  static void init() {
    if (_initialized) return;
    _initialized = true;

    // Tangkap Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      _logError('Flutter Error', details.exception, details.stack);
    };

    // Tangkap async errors yang tidak tertangkap
    PlatformDispatcher.instance.onError = (error, stack) {
      _logError('Async Error', error, stack);
      return true;
    };

    // Tangkap Zone errors
    runZonedGuarded(() {}, (error, stack) {
      _logError('Zone Error', error, stack);
    });
  }

  /// Log error ke file dan debug console.
  static Future<void> _logError(String type, Object error, StackTrace? stack) async {
    final timestamp = DateTime.now().toIso8601String();
    final message = '[$timestamp] $type: $error\n${stack ?? ''}\n---\n';

    // Debug console
    debugPrint(message);

    // Tulis ke file log
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/error_log.txt');
      await file.writeAsString(message, mode: FileMode.append);
    } catch (_) {
      // Gagal tulis log — abaikan
    }
  }

  /// Get isi file error log.
  static Future<String> getErrorLog() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/error_log.txt');
      if (await file.exists()) {
        return await file.readAsString();
      }
    } catch (_) {}
    return '';
  }

  /// Hapus file error log.
  static Future<void> clearErrorLog() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/error_log.txt');
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  /// Classify error untuk user-friendly message.
  static String getUserMessage(Object error) {
    final errorStr = error.toString().toLowerCase();

    if (errorStr.contains('socket') ||
        errorStr.contains('network') ||
        errorStr.contains('connection') ||
        errorStr.contains('timeout') ||
        errorStr.contains('host')) {
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }

    if (errorStr.contains('401') || errorStr.contains('unauthorized')) {
      return 'Sesi Anda telah berakhir. Silakan login kembali.';
    }

    if (errorStr.contains('403') || errorStr.contains('forbidden')) {
      return 'Anda tidak memiliki akses untuk melakukan ini.';
    }

    if (errorStr.contains('404') || errorStr.contains('not found')) {
      return 'Data yang diminta tidak ditemukan.';
    }

    if (errorStr.contains('500') || errorStr.contains('server')) {
      return 'Terjadi kesalahan pada server. Coba lagi nanti.';
    }

    if (errorStr.contains('format') || errorStr.contains('parse')) {
      return 'Data yang diterima tidak valid.';
    }

    return 'Terjadi kesalahan tidak terduga. Coba lagi.';
  }

  /// Cek apakah error adalah network error.
  static bool isNetworkError(Object error) {
    return error is SocketException ||
        error is TimeoutException ||
        error.toString().toLowerCase().contains('network') ||
        error.toString().toLowerCase().contains('connection');
  }
}
