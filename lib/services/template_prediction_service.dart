// lib/services/template_prediction_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';

/// Model untuk template suggestion.
class TemplateSuggestion {
  final String kategori;
  final double nominal;
  final String? deskripsi;
  final String? fromAccountName;
  final String confidence; // 'high', 'medium', 'low'

  TemplateSuggestion({
    required this.kategori,
    required this.nominal,
    this.deskripsi,
    this.fromAccountName,
    this.confidence = 'medium',
  });
}

/// Service untuk prediksi template berdasarkan waktu + kebiasaan.
/// Logic: cari transaksi terakhir di waktu + hari yang sama.
class TemplatePredictionService {
  /// Mendapatkan suggestion berdasarkan waktu saat ini.
  /// "Jumat 19:00, biasanya kamu beli Kopi Susu Rp25rb di Kas Toko"
  static TemplateSuggestion? getSuggestion() {
    final box = Hive.box<Transaction>('transactions');
    if (box.isEmpty) return null;

    final now = DateTime.now();
    final currentHour = now.hour;
    final currentWeekday = now.weekday; // 1=Senin, 7=Minggu

    final transactions = box.values.toList();

    // Cari transaksi yang mirip: hari yang sama, jam yang sama (±2 jam)
    final similar = transactions.where((t) {
      final sameDay = t.timestamp.weekday == currentWeekday;
      final sameHour = (t.timestamp.hour - currentHour).abs() <= 2;
      return sameDay && sameHour && t.type == 'pengeluaran';
    }).toList();

    if (similar.isEmpty) return null;

    // Group by kategori+nominal, hitung frekuensi
    final Map<String, List<Transaction>> grouped = {};
    for (final t in similar) {
      final key = '${t.kategori}_${t.nominal.toStringAsFixed(0)}';
      grouped.putIfAbsent(key, () => []).add(t);
    }

    // Cari yang paling sering
    String? bestKey;
    int bestCount = 0;
    grouped.forEach((key, list) {
      if (list.length > bestCount) {
        bestCount = list.length;
        bestKey = key;
      }
    });

    if (bestKey == null || bestCount < 2) return null;

    final bestList = grouped[bestKey]!;
    final mostRecent = bestList.reduce(
        (a, b) => a.timestamp.isAfter(b.timestamp) ? a : b);

    final confidence = bestCount >= 5
        ? 'high'
        : bestCount >= 3
            ? 'medium'
            : 'low';

    return TemplateSuggestion(
      kategori: mostRecent.kategori,
      nominal: mostRecent.nominal,
      deskripsi: mostRecent.deskripsi,
      fromAccountName: mostRecent.fromAccountId,
      confidence: confidence,
    );
  }

  /// Mendapatkan beberapa suggestion sekaligus.
  static List<TemplateSuggestion> getMultipleSuggestions({int limit = 3}) {
    final box = Hive.box<Transaction>('transactions');
    if (box.isEmpty) return [];

    final now = DateTime.now();
    final currentHour = now.hour;
    final currentWeekday = now.weekday;

    final transactions = box.values.toList();

    final similar = transactions.where((t) {
      final sameDay = t.timestamp.weekday == currentWeekday;
      final sameHour = (t.timestamp.hour - currentHour).abs() <= 2;
      return sameDay && sameHour && t.type == 'pengeluaran';
    }).toList();

    if (similar.isEmpty) return [];

    final Map<String, List<Transaction>> grouped = {};
    for (final t in similar) {
      final key = '${t.kategori}_${t.nominal.toStringAsFixed(0)}';
      grouped.putIfAbsent(key, () => []).add(t);
    }

    final entries = grouped.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));

    return entries.take(limit).map((entry) {
      final list = entry.value;
      final mostRecent = list.reduce(
          (a, b) => a.timestamp.isAfter(b.timestamp) ? a : b);
      final confidence = list.length >= 5
          ? 'high'
          : list.length >= 3
              ? 'medium'
              : 'low';

      return TemplateSuggestion(
        kategori: mostRecent.kategori,
        nominal: mostRecent.nominal,
        deskripsi: mostRecent.deskripsi,
        fromAccountName: mostRecent.fromAccountId,
        confidence: confidence,
      );
    }).toList();
  }

  /// Format label waktu untuk display.
  static String getTimeLabel() {
    final now = DateTime.now();
    final dayNames = [
      '', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
    ];
    return '${dayNames[now.weekday]} ${now.hour}:${now.minute.toString().padLeft(2, '0')}';
  }
}
