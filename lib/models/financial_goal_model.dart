// lib/models/financial_goal_model.dart

import 'package:hive/hive.dart';

part 'financial_goal_model.g.dart';

@HiveType(typeId: 2)
class FinancialGoal {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String namaTujuan;

  @HiveField(2)
  final double targetNominal;

  @HiveField(3)
  final double danaTerkumpul;

  @HiveField(4)
  final DateTime targetTanggal;

  // Field baru yang ditambahkan
  @HiveField(5)
  final String? deskripsiTujuan; // Deskripsi tujuan (opsional)
  @HiveField(6)
  final int? prioritas; // Prioritas tujuan (1=High, 2=Medium, 3=Low, opsional)
  @HiveField(7)
  final bool displayHome; // Tampilkan di home screen
  @HiveField(8)
  final String? accountId; // ID akun terkait (opsional)

  FinancialGoal({
    required this.id,
    required this.namaTujuan,
    required this.targetNominal,
    required this.danaTerkumpul,
    required this.targetTanggal,
    this.deskripsiTujuan, // Tambahkan ke constructor
    this.prioritas, // Tambahkan ke constructor
    this.displayHome = true,
    this.accountId,
  });

  FinancialGoal.empty()
      : id = '',
        namaTujuan = '',
        targetNominal = 0.0,
        danaTerkumpul = 0.0,
        targetTanggal = DateTime.now().add(const Duration(days: 365)),
        deskripsiTujuan = null, // Inisialisasi field baru
        prioritas = null, // Inisialisasi field baru
        displayHome = true,
        accountId = null;

  FinancialGoal copyWith({
    String? id,
    String? namaTujuan,
    double? targetNominal,
    double? danaTerkumpul,
    DateTime? targetTanggal,
    String? deskripsiTujuan, // Tambahkan ke copyWith
    int? prioritas, // Tambahkan ke copyWith
    bool? displayHome,
    String? accountId,
  }) {
    return FinancialGoal(
      id: id ?? this.id,
      namaTujuan: namaTujuan ?? this.namaTujuan,
      targetNominal: targetNominal ?? this.targetNominal,
      danaTerkumpul: danaTerkumpul ?? this.danaTerkumpul,
      targetTanggal: targetTanggal ?? this.targetTanggal,
      deskripsiTujuan:
          deskripsiTujuan ?? this.deskripsiTujuan, // Perbarui field baru
      prioritas: prioritas ?? this.prioritas, // Perbarui field baru
      displayHome: displayHome ?? this.displayHome,
      accountId: accountId ?? this.accountId,
    );
  }
}
