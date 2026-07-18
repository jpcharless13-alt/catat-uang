// lib/services/biometric_service.dart

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service untuk autentikasi biometric (fingerprint/face ID) dan PIN.
class BiometricService {
  static final LocalAuthentication _localAuth = LocalAuthentication();
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _keyBiometricEnabled = 'biometric_lock_enabled';
  static const String _keyPinEnabled = 'pin_lock_enabled';
  static const String _keyPinHash = 'pin_hash';
  static const String _keyLockActive = 'app_lock_active';

  // --- Ketersediaan Biometric ---

  /// Cek apakah device support biometric.
  static Future<bool> isBiometricAvailable() async {
    if (kIsWeb) return false;
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return canCheck && isDeviceSupported;
    } catch (e) {
      return false;
    }
  }

  /// Get daftar biometric yang tersedia (fingerprint, face, iris).
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    if (kIsWeb) return [];
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  /// Cek apakah minimal satu metode lock aktif.
  static Future<bool> isLockActive() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLockActive) ?? false;
  }

  /// Cek apakah biometric lock aktif.
  static Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyBiometricEnabled) ?? false;
  }

  /// Cek apakah PIN lock aktif.
  static Future<bool> isPinEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPinEnabled) ?? false;
  }

  // --- Autentikasi Biometric ---

  /// Jalankan autentikasi biometric. Return true jika berhasil.
  static Future<bool> authenticate() async {
    if (kIsWeb) return false;
    try {
      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Sentuh sensor untuk membuka aplikasi',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Izinkan fallback ke PIN device
          useErrorDialogs: true,
        ),
      );
      return didAuthenticate;
    } catch (e) {
      return false;
    }
  }

  // --- PIN Management ---

  /// Simpan PIN baru (disimpan sebagai hash sederhana).
  static Future<void> setPin(String pin) async {
    await _secureStorage.write(key: _keyPinHash, value: _hashPin(pin));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPinEnabled, true);
    await _updateLockStatus(prefs);
  }

  /// Verifikasi PIN yang dimasukkan user.
  static Future<bool> verifyPin(String pin) async {
    final storedHash = await _secureStorage.read(key: _keyPinHash);
    if (storedHash == null) return false;
    return storedHash == _hashPin(pin);
  }

  /// Hapus PIN.
  static Future<void> removePin() async {
    await _secureStorage.delete(key: _keyPinHash);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPinEnabled, false);
    await _updateLockStatus(prefs);
  }

  // --- Toggle Settings ---

  /// Enable/disable biometric lock.
  static Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBiometricEnabled, enabled);
    await _updateLockStatus(prefs);
  }

  /// Enable/disable PIN lock.
  static Future<void> setPinEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPinEnabled, enabled);
    await _updateLockStatus(prefs);
  }

  // --- Helpers ---

  /// Update status lock aktif (biometric ATAU PIN salah satu aktif).
  static Future<void> _updateLockStatus(SharedPreferences prefs) async {
    final biometric = prefs.getBool(_keyBiometricEnabled) ?? false;
    final pin = prefs.getBool(_keyPinEnabled) ?? false;
    await prefs.setBool(_keyLockActive, biometric || pin);
  }

  /// Hash PIN sederhana (bukan kriptografi berat, cukup untuk PIN 4 digit).
  static String _hashPin(String pin) {
    // XOR-based hash sederhana untuk PIN pendek
    int hash = 0;
    for (int i = 0; i < pin.length; i++) {
      hash = (hash * 31 + pin.codeUnitAt(i)) & 0x7FFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
