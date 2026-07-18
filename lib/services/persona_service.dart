// lib/services/persona_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import '../models/persona_model.dart';
import '../models/transaction_model.dart';
import 'api_service.dart';

/// Service untuk mengelola persona user dan AI insight.
class PersonaService {
  static const String _personaBoxName = 'persona';

  /// Ambil persona user dari API (dengan fallback ke local).
  static Future<UserPersona> getPersona() async {
    try {
      final result = await ApiService.getPersona();
      if (result['success'] == true) {
        final persona = UserPersona.fromJson(result['data']);
        // Simpan ke local cache
        await _saveToLocal(persona);
        return persona;
      }
    } catch (_) {
      // Fallback ke local
    }
    return _getFromLocal();
  }

  /// Update persona user.
  static Future<UserPersona?> updatePersona(String personaType) async {
    try {
      final result = await ApiService.updatePersona(personaType);
      if (result['success'] == true) {
        final persona = UserPersona.fromJson(result['data']);
        await _saveToLocal(persona);
        // Update juga di settings box untuk kompatibilitas
        final settingsBox = Hive.box('settings');
        await settingsBox.put('user_persona_confirmed', personaType);
        return persona;
      }
    } catch (e) {
      // print('Error updating persona: $e');
    }
    return null;
  }

  /// Ambil AI insight harian dari API.
  static Future<DailyInsight?> getInsightHarian() async {
    try {
      final result = await ApiService.getInsightHarian();
      if (result['success'] == true) {
        return DailyInsight.fromJson(result['data']);
      }
    } catch (_) {
      // Fallback: generate insight lokal sederhana
    }
    return _generateLocalInsight();
  }

  /// Force refresh insight.
  static Future<DailyInsight?> refreshInsight() async {
    try {
      await ApiService.refreshInsight();
      return await getInsightHarian();
    } catch (_) {
      return null;
    }
  }

  /// Ambil preview notifikasi.
  static Future<List<NotificationPreview>> getNotificationPreview() async {
    try {
      final result = await ApiService.getNotificationPreview();
      if (result['success'] == true) {
        final previews = (result['data']['previews'] as List)
            .map((p) => NotificationPreview.fromJson(p))
            .toList();
        return previews;
      }
    } catch (_) {
      // Fallback
    }
    return _generateLocalPreview();
  }

  /// Simpan persona ke local Hive.
  static Future<void> _saveToLocal(UserPersona persona) async {
    final box = await Hive.openBox(_personaBoxName);
    await box.put('current_persona', persona.toJson());
  }

  /// Ambil persona dari local Hive.
  static UserPersona _getFromLocal() {
    final settingsBox = Hive.box('settings');
    final personaType = settingsBox.get('user_persona_confirmed') ?? 'genz';
    return UserPersona(
      id: 'local',
      userId: 'local',
      personaType: personaType,
    );
  }

  /// Generate insight lokal sederhana sebagai fallback.
  static DailyInsight? _generateLocalInsight() {
    final settingsBox = Hive.box('settings');
    final personaType = settingsBox.get('user_persona_confirmed') ?? 'genz';

    final transactionBox = Hive.box<Transaction>('transactions');
    if (transactionBox.isEmpty) return null;

    final now = DateTime.now();
    final startOfWeek = now.subtract(const Duration(days: 7));

    final weekTransactions = transactionBox.values
        .where((t) => t.timestamp.isAfter(startOfWeek))
        .toList();

    final pengeluaran = weekTransactions.where((t) => t.type == 'pengeluaran').toList();
    final totalPengeluaran = pengeluaran.fold(0.0, (sum, t) => sum + t.nominal);

    // Kategori terbesar
    final kategoriMap = <String, double>{};
    for (var t in pengeluaran) {
      kategoriMap[t.kategori] = (kategoriMap[t.kategori] ?? 0) + t.nominal;
    }
    final sortedKategori = kategoriMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topKategori = sortedKategori.isNotEmpty ? sortedKategori.first : null;
    final topPersen = totalPengeluaran > 0 && topKategori != null
        ? ((topKategori.value / totalPengeluaran) * 100).round()
        : 0;

    // Generate berdasarkan persona
    String insight;
    String mood;
    String? action;

    if (personaType == 'ayah') {
      insight = totalPengeluaran > 0
          ? 'Total pengeluaran minggu ini: Rp ${_formatRupiah(totalPengeluaran)}${topKategori != null ? ", dominan di ${topKategori.key} ($topPersen%)" : ''}. Evaluasi untuk menjaga keseimbangan keuangan.'
          : 'Belum ada data transaksi minggu ini.';
      mood = 'formal_neutral';
      action = 'Review laporan keuangan';
    } else if (personaType == 'ibu') {
      insight = totalPengeluaran > 0
          ? 'Bunda, minggu ini pengeluaran Rp ${_formatRupiah(totalPengeluaran)}${topKategori != null ? ", terbesar di ${topKategori.key}" : ''}. Yuk, evaluasi untuk minggu depan!'
          : 'Bunda belum ada transaksi minggu ini. Jangan lupa catat ya!';
      mood = 'warm_neutral';
      action = 'Catat transaksi hari ini';
    } else {
      insight = totalPengeluaran > 0
          ? 'Minggu ini kamu habis Rp ${_formatRupiah(totalPengeluaran)}${topKategori != null ? ", paling banyak untuk ${topKategori.key} ($topPersen%)" : ''}. ${topPersen > 40 ? 'Coba kurangin sedikit!' : 'Lumayan!'}'
          : 'Belum ada transaksi minggu ini. Entah kamu lagi hemat, atau lupa catat 😄';
      mood = 'playful';
      action = 'Catat transaksimu!';
    }

    return DailyInsight(
      persona: personaType,
      insight: insight,
      mood: mood,
      action: action,
      cached: false,
    );
  }

  /// Generate preview notifikasi lokal sebagai fallback.
  static List<NotificationPreview> _generateLocalPreview() {
    final settingsBox = Hive.box('settings');
    final personaType = settingsBox.get('user_persona_confirmed') ?? 'genz';

    final Map<String, Map<String, String>> previews = {
      'genz': {
        'budget_over': 'Yah, budget Nongkrong & Kafe sudah over! Kopi instan di rumah gak seburuk itu kok ☕',
        'tagihan_reminder': 'Eh, Listrik jatuh tempo 3 hari lagi! Bayar sekarang aja biar lega 😎',
        'no_spend_day': 'YES! Kamu berhasil melewati hari ini tanpa keluar uang! 🏆',
      },
      'ayah': {
        'budget_over': 'Anggaran Nongkrong & Kafe telah melebihi batas. Evaluasi pengeluaran non-esensial diperlukan.',
        'tagihan_reminder': 'Tagihan Listrik akan jatuh tempo dalam 3 hari. Pastikan dana tersedia.',
        'no_spend_day': 'Disiplin finansial yang baik hari ini. Tidak ada pengeluaran tercatat. ✅',
      },
      'ibu': {
        'budget_over': 'Bunda, anggaran Nongkrong & Kafe sudah melebihi batas. Yuk, cari alternatif yang lebih hemat. 💪',
        'tagihan_reminder': 'Bunda, Listrik jatuh tempo 3 hari lagi. Yuk, siapkan dananya! ✨',
        'no_spend_day': 'Alhamdulillah, hari ini Bunda tidak ada pengeluaran! 💖',
      },
    };

    final personaPreviews = previews[personaType] ?? previews['genz']!;
    return personaPreviews.entries
        .map((e) => NotificationPreview(
              trigger: e.key,
              title: e.key.replaceAll('_', ' ').toUpperCase(),
              body: e.value,
            ))
        .toList();
  }

  static String _formatRupiah(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}
