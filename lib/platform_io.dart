// lib/platform_io.dart
// File ini digunakan untuk platform Android di mana dart:io dan
// android_alarm_manager_plus tersedia.
import 'dart:io';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'main.dart'; // Impor main.dart untuk mengakses alarmCallback

bool get isAndroidPlatform => Platform.isAndroid;

Future<void> initializeAlarmManager() async {
  try {
    // Run in microtask to avoid blocking UI thread
    await Future.microtask(() async {
      await AndroidAlarmManager.initialize();
    });
  } catch (_) {
    // Abaikan kesalahan inisialisasi untuk menghindari crash saat aplikasi dimulai
  }
}

Future<void> schedulePeriodicAlarm() async {
  if (Platform.isAndroid) {
    const int alarmId = 1001;
    try {
      // Run in microtask to avoid blocking UI thread
      await Future.microtask(() async {
        await AndroidAlarmManager.periodic(
          const Duration(hours: 6),
          alarmId,
          alarmCallback,
          wakeup: true,
          rescheduleOnReboot: true,
          exact: false,
        );
      });
    } catch (_) {
      // Abaikan kesalahan penjadwalan untuk menghindari crash pada perangkat yang salah konfigurasi
    }
  }
}
