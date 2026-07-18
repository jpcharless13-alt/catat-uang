// lib/models/budget_model.dart

import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 1)
class Budget {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String kategori;

  @HiveField(2)
  final double totalAnggaran;

  @HiveField(3)
  final String periode;

  @HiveField(4)
  final DateTime tanggalMulai;

  @HiveField(5)
  final String userId;

  // Budget Detail fields (Fase 2)
  @HiveField(6)
  final String? periodType; // 'weekly', 'monthly', 'yearly', 'custom'

  @HiveField(7)
  final double? flexibilityPercent; // default 10%

  @HiveField(8)
  final bool? allowCarryOver;

  @HiveField(9)
  final double? maxCarryOverAmount;

  @HiveField(10)
  final bool? notificationEnabled;

  @HiveField(11)
  final String? categoryId;

  @HiveField(12)
  final String? bookId;

  @HiveField(13)
  final double? carryOverAmount; // sisa dari bulan lalu

  Budget({
    required this.id,
    required this.kategori,
    required this.totalAnggaran,
    required this.periode,
    required this.tanggalMulai,
    this.userId = 'default_user',
    this.periodType,
    this.flexibilityPercent,
    this.allowCarryOver,
    this.maxCarryOverAmount,
    this.notificationEnabled,
    this.categoryId,
    this.bookId,
    this.carryOverAmount,
  });

  Budget.empty()
      : id = '',
        kategori = '',
        totalAnggaran = 0.0,
        periode = 'Bulanan',
        tanggalMulai = DateTime.now(),
        userId = 'default_user',
        periodType = 'monthly',
        flexibilityPercent = 10.0,
        allowCarryOver = false,
        maxCarryOverAmount = null,
        notificationEnabled = true,
        categoryId = null,
        bookId = null,
        carryOverAmount = 0.0;

  Budget copyWith({
    String? id,
    String? kategori,
    double? totalAnggaran,
    String? periode,
    DateTime? tanggalMulai,
    String? userId,
    String? periodType,
    double? flexibilityPercent,
    bool? allowCarryOver,
    double? maxCarryOverAmount,
    bool? notificationEnabled,
    String? categoryId,
    String? bookId,
    double? carryOverAmount,
  }) {
    return Budget(
      id: id ?? this.id,
      kategori: kategori ?? this.kategori,
      totalAnggaran: totalAnggaran ?? this.totalAnggaran,
      periode: periode ?? this.periode,
      tanggalMulai: tanggalMulai ?? this.tanggalMulai,
      userId: userId ?? this.userId,
      periodType: periodType ?? this.periodType,
      flexibilityPercent: flexibilityPercent ?? this.flexibilityPercent,
      allowCarryOver: allowCarryOver ?? this.allowCarryOver,
      maxCarryOverAmount: maxCarryOverAmount ?? this.maxCarryOverAmount,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      categoryId: categoryId ?? this.categoryId,
      bookId: bookId ?? this.bookId,
      carryOverAmount: carryOverAmount ?? this.carryOverAmount,
    );
  }
}
