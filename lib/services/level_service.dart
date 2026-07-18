// lib/services/level_service.dart
// Hitung level pengguna dari total transaksi yang dicatat.

import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/user_level.dart';

class LevelService {
  LevelService._();

  /// Hitung total transaksi yang sudah dicatat.
  static int hitungTotalTransaksi() {
    final box = Hive.box<Transaction>('transactions');
    return box.length;
  }

  /// Dapatkan level saat ini berdasarkan jumlah transaksi.
  static UserLevel getCurrentLevel() {
    final total = hitungTotalTransaksi();
    UserLevel current = UserLevel.allLevels.first;
    for (final level in UserLevel.allLevels) {
      if (total >= level.threshold) {
        current = level;
      }
    }
    return current;
  }

  /// Dapatkan progress ke level berikutnya (0.0–1.0).
  static double getProgress() {
    final total = hitungTotalTransaksi();
    final current = getCurrentLevel();
    return current.progressToNext(total);
  }

  /// Dapatkan level berikutnya, atau null jika sudah max.
  static UserLevel? getNextLevel() {
    final current = getCurrentLevel();
    final idx = UserLevel.allLevels.indexOf(current);
    if (idx < UserLevel.allLevels.length - 1) {
      return UserLevel.allLevels[idx + 1];
    }
    return null;
  }

  /// Hitung sisa transaksi untuk naik level.
  static int getTransaksiNeeded() {
    final total = hitungTotalTransaksi();
    final next = getNextLevel();
    if (next == null) return 0;
    return (next.threshold - total).clamp(0, 999);
  }
}
