// lib/platform_stub.dart
// This file is used for web or non-Android platforms where dart:io and
// android_alarm_manager_plus are not available.

bool get isAndroidPlatform => false;

Future<void> initializeAlarmManager() async {
  // No-op for non-Android platforms
}

Future<void> schedulePeriodicAlarm() async {
  // No-op for non-Android platforms
}
