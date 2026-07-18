// lib/services/persona_inference_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/services/notification_service.dart';

class PersonaInferenceService {
  static final _notificationService = NotificationService();
  static int _notifIdCounter = 1000;

  static Future<void> runInferenceChecks() async {
    // debugPrint("🧠 Menjalankan pengecekan inferensi persona...");

    final settingsBox = Hive.box('settings');

    // Jika persona sudah dikonfirmasi, hentikan pengecekan.
    if (settingsBox.get('user_persona_confirmed') != null) {
      // debugPrint("🧠 Persona sudah dikonfirmasi, pengecekan dilewati.");
      return;
    }

    await _checkPetaniPersona(settingsBox);
    await _checkWarungPersona(settingsBox);
    await _checkKulinerPersona(settingsBox);
    await _checkPegawaiPersona(settingsBox);

    // debugPrint("🧠 Pengecekan inferensi persona selesai.");
  }

  /// Helper untuk menyimpan persona dan mengirim notifikasi konfirmasi
  static Future<void> _confirmPersona(
      Box settingsBox, String personaName, String notificationBody) async {
    await settingsBox.put('user_persona_confirmed', personaName);
    await _notificationService.showNotification(
      id: _notifIdCounter++,
      title: 'Persona Keuangan Terdeteksi!',
      body: notificationBody,
    );
  }

  static Future<void> _checkPetaniPersona(Box settingsBox) async {
    const flag = 'checked_petani_persona';
    if (settingsBox.get(flag, defaultValue: false) == true) return;

    final transactionBox = Hive.box<Transaction>('transactions');
    final keywords = ['pupuk', 'bibit', 'pestisida', 'traktor', 'panen'];

    int evidenceCount = 0;
    for (var transaction in transactionBox.values) {
      for (var keyword in keywords) {
        if (transaction.deskripsi.toLowerCase().contains(keyword) ||
            transaction.kategori.toLowerCase().contains(keyword)) {
          evidenceCount++;
          break;
        }
      }
    }

    if (evidenceCount >= 2) {
      await _confirmPersona(settingsBox, 'Petani Milenial',
          'Kami mendeteksi Anda sebagai Petani Milenial! Aplikasi akan memberikan tips yang relevan. 👨‍🌾');
    }
    await settingsBox.put(flag, true);
  }

  static Future<void> _checkWarungPersona(Box settingsBox) async {
    const flag = 'checked_warung_persona';
    if (settingsBox.get(flag, defaultValue: false) == true) return;

    final transactionBox = Hive.box<Transaction>('transactions');
    final keywords = [
      'indomie',
      'oreo',
      'aqua galon',
      'teh botol',
      'kopi sachet',
      'grosir'
    ];
    int evidenceCount = 0;

    for (var transaction in transactionBox.values) {
      if (transaction.type == 'pengeluaran' && transaction.nominal > 200000) {
        for (var keyword in keywords) {
          if (transaction.deskripsi.toLowerCase().contains(keyword)) {
            evidenceCount++;
            break;
          }
        }
      }
    }

    if (evidenceCount >= 2) {
      await _confirmPersona(settingsBox, 'Pemilik Warung',
          'Aplikasi mendeteksi Anda sebagai Pemilik Warung. Nantikan wawasan bisnis dari kami! 🏪');
    }
    await settingsBox.put(flag, true);
  }

  static Future<void> _checkKulinerPersona(Box settingsBox) async {
    const flag = 'checked_kuliner_persona';
    if (settingsBox.get(flag, defaultValue: false) == true) return;

    final transactionBox = Hive.box<Transaction>('transactions');
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    final totalBelanjaBahan = transactionBox.values
        .where((t) =>
            (t.kategori.toLowerCase().contains('belanja dapur') ||
                t.kategori.toLowerCase().contains('bahan makanan')) &&
            t.timestamp.isAfter(startOfMonth) &&
            t.type == 'pengeluaran')
        .fold(0.0, (sum, item) => sum + item.nominal);

    if (totalBelanjaBahan > 5000000) {
      await _confirmPersona(settingsBox, 'Pengusaha Kuliner',
          'Profil Anda cocok sebagai Pengusaha Kuliner. Kami akan siapkan tips untuk bisnis Anda! 🍳');
    }
    await settingsBox.put(flag, true);
  }

  static Future<void> _checkPegawaiPersona(Box settingsBox) async {
    const flag = 'checked_pegawai_persona';
    if (settingsBox.get(flag, defaultValue: false) == true) return;

    final transactionBox = Hive.box<Transaction>('transactions');
    final now = DateTime.now();

    int consecutiveMonthsWithSalary = 0;
    for (int i = 0; i < 3; i++) {
      final monthToCheck = DateTime(now.year, now.month - i, 1);
      final endOfMonth = DateTime(now.year, now.month - i + 1, 0);

      final hasSalaryThisMonth = transactionBox.values.any((t) =>
          t.type == 'pemasukan' &&
          t.timestamp.isAfter(monthToCheck) &&
          t.timestamp.isBefore(endOfMonth) &&
          (t.kategori.toLowerCase().contains('gaji') || t.nominal > 2000000));

      if (hasSalaryThisMonth) {
        consecutiveMonthsWithSalary++;
      }
    }

    if (consecutiveMonthsWithSalary >= 2) {
      await _confirmPersona(settingsBox, 'Karyawan',
          'Pola pemasukan Anda terdeteksi sebagai Karyawan. Dapatkan tips mengatur gaji dari kami! 👔');
    }
    await settingsBox.put(flag, true);
  }
}
