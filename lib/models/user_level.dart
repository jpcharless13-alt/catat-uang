// lib/models/user_level.dart
// Level system: Belum Ngopi → Coffee Master

class UserLevel {
  final int level;
  final String name;
  final String icon;
  final int threshold; // minimum transaksi untuk level ini
  final int nextThreshold; // threshold level berikutnya

  const UserLevel({
    required this.level,
    required this.name,
    required this.icon,
    required this.threshold,
    required this.nextThreshold,
  });

  /// Semua level yang tersedia (urut dari bawah ke atas).
  static const List<UserLevel> allLevels = [
    UserLevel(level: 0, name: 'Belum Ngopi', icon: '☕', threshold: 0, nextThreshold: 1),
    UserLevel(level: 1, name: 'Ngopi Ringan', icon: '☕☕', threshold: 1, nextThreshold: 4),
    UserLevel(level: 2, name: 'Ngopi Rutin', icon: '☕☕☕', threshold: 4, nextThreshold: 7),
    UserLevel(level: 3, name: 'Barista', icon: '☕☕☕☕', threshold: 7, nextThreshold: 10),
    UserLevel(level: 4, name: 'Coffee Master', icon: '☕☕☕☕☕', threshold: 10, nextThreshold: 999),
  ];

  /// Hitung progress 0.0–1.0 ke level berikutnya.
  double progressToNext(int totalTransactions) {
    if (nextThreshold <= threshold) return 1.0;
    final range = nextThreshold - threshold;
    final current = totalTransactions - threshold;
    return (current / range).clamp(0.0, 1.0);
  }
}
