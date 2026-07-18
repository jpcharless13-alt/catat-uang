// lib/models/recurring_transaction_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart'; // Digunakan untuk menghasilkan ID unik

part 'recurring_transaction_model.g.dart';

/// Model untuk merepresentasikan aturan transaksi berulang (misal: cicilan, langganan).
@HiveType(typeId: 4) // Type ID unik untuk Hive
class RecurringTransaction {
  @HiveField(0)
  final String id; // ID unik untuk setiap aturan berulang
  @HiveField(1)
  final String userId; // ID pengguna yang memiliki aturan ini
  @HiveField(2)
  final String type; // Tipe transaksi: 'pemasukan' atau 'pengeluaran'
  @HiveField(3)
  final String
      kategori; // Kategori transaksi (misal: "Cicilan Motor", "Langganan Netflix")
  @HiveField(4)
  final double nominal; // Jumlah nominal transaksi
  @HiveField(5)
  final String deskripsi; // Deskripsi singkat transaksi
  @HiveField(6)
  final String
      frekuensi; // Frekuensi pengulangan: 'Harian', 'Mingguan', 'Bulanan', 'Tahunan'
  @HiveField(7)
  final DateTime tanggalMulai; // Tanggal mulai aturan ini berlaku
  @HiveField(8)
  final DateTime? tanggalAkhir; // Tanggal berakhir aturan ini (opsional)
  @HiveField(9)
  final String? fromAccountId; // Akun asal uang (untuk pengeluaran berulang)
  @HiveField(10)
  final String? toAccountId; // Akun tujuan uang (untuk pemasukan berulang)
  @HiveField(11)
  final String? linkedGoalId; // ID tujuan finansial jika terkait (opsional)
  @HiveField(12)
  final DateTime
      nextDueDate; // Tanggal jatuh tempo berikutnya untuk transaksi otomatis
  @HiveField(13)
  final String? debtLoanId; // Relasi ke DebtLoan master (opsional)

  RecurringTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.kategori,
    required this.nominal,
    required this.deskripsi,
    required this.frekuensi,
    required this.tanggalMulai,
    this.tanggalAkhir,
    this.fromAccountId,
    this.toAccountId,
    this.linkedGoalId,
    required this.nextDueDate, // nextDueDate wajib ada
    this.debtLoanId, // opsional
  });

  /// Factory constructor untuk membuat objek RecurringTransaction kosong atau default.
  factory RecurringTransaction.empty() {
    return RecurringTransaction(
      id: const Uuid().v4(),
      userId: 'default_user', // Placeholder untuk konteks satu pengguna
      type: 'pengeluaran',
      kategori: '',
      nominal: 0.0,
      deskripsi: '',
      frekuensi: 'Bulanan',
      tanggalMulai: DateTime.now(),
      nextDueDate: DateTime.now(), // Default nextDueDate adalah sekarang
      debtLoanId: null,
    );
  }

  /// Metode untuk membuat salinan objek RecurringTransaction dengan beberapa field yang diperbarui.
  RecurringTransaction copyWith({
    String? id,
    String? userId, // Pastikan userId juga bisa di-copyWith
    String? type,
    String? kategori,
    double? nominal,
    String? deskripsi,
    String? frekuensi,
    DateTime? tanggalMulai,
    DateTime? tanggalAkhir,
    String? fromAccountId,
    String? toAccountId,
    String? linkedGoalId,
    DateTime? nextDueDate,
    String? debtLoanId,
  }) {
    return RecurringTransaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      kategori: kategori ?? this.kategori,
      nominal: nominal ?? this.nominal,
      deskripsi: deskripsi ?? this.deskripsi,
      frekuensi: frekuensi ?? this.frekuensi,
      tanggalMulai: tanggalMulai ?? this.tanggalMulai,
      tanggalAkhir: tanggalAkhir ?? this.tanggalAkhir,
      fromAccountId: fromAccountId ?? this.fromAccountId,
      toAccountId: toAccountId ?? this.toAccountId,
      linkedGoalId: linkedGoalId ?? this.linkedGoalId,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      debtLoanId: debtLoanId ?? this.debtLoanId,
    );
  }
}
