// lib/models/debt_loan_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart'; // Digunakan untuk menghasilkan ID unik

part 'debt_loan_model.g.dart';

/// Model untuk merepresentasikan entitas master utang atau piutang.
/// Ini akan melacak detail utama dari setiap utang/piutang terpisah dari transaksi pembayarannya.
@HiveType(typeId: 6) // Type ID unik untuk Hive
class DebtLoan {
  @HiveField(0)
  final String id; // ID unik untuk setiap utang/piutang
  @HiveField(1)
  final String userId; // ID pengguna yang memiliki utang/piutang ini
  @HiveField(2)
  final String
      namaPihak; // Nama orang/entitas yang terlibat (misal: "Budi", "Bank ABC")
  @HiveField(3)
  final String
      tipe; // Tipe: 'utang' (Anda berutang) atau 'piutang' (orang lain berutang ke Anda)
  @HiveField(4)
  final double jumlahPokok; // Total jumlah pinjaman awal
  @HiveField(5)
  final double jumlahTerbayar; // Total jumlah yang sudah dibayar/diterima
  @HiveField(6)
  final DateTime tanggalMulai; // Tanggal utang/piutang dimulai
  @HiveField(7)
  final DateTime? tanggalJatuhTempo; // Tanggal jatuh tempo (opsional)
  @HiveField(8)
  final String deskripsi; // Deskripsi tambahan tentang utang/piutang
  @HiveField(9)
  final double? cicilanBulanan; // Jumlah cicilan per bulan jika dicicil
  @HiveField(10)
  final int? tenorBulan; // Jumlah bulan tenor cicilan

  DebtLoan({
    required this.id,
    required this.userId,
    required this.namaPihak,
    required this.tipe,
    required this.jumlahPokok,
    required this.jumlahTerbayar,
    required this.tanggalMulai,
    this.tanggalJatuhTempo,
    this.deskripsi = '',
    this.cicilanBulanan,
    this.tenorBulan,
  });

  /// Factory constructor untuk membuat objek DebtLoan kosong atau default.
  factory DebtLoan.empty() {
    return DebtLoan(
      id: const Uuid().v4(),
      userId: 'default_user', // Placeholder untuk konteks satu pengguna
      namaPihak: '',
      tipe: 'utang',
      jumlahPokok: 0.0,
      jumlahTerbayar: 0.0,
      tanggalMulai: DateTime.now(),
    );
  }

  /// Metode untuk membuat salinan objek DebtLoan dengan beberapa field yang diperbarui.
  DebtLoan copyWith({
    String? id,
    String? userId, // Pastikan userId juga bisa di-copyWith
    String? namaPihak,
    String? tipe,
    double? jumlahPokok,
    double? jumlahTerbayar,
    DateTime? tanggalMulai,
    DateTime? tanggalJatuhTempo,
    String? deskripsi,
    double? cicilanBulanan,
    int? tenorBulan,
  }) {
    return DebtLoan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      namaPihak: namaPihak ?? this.namaPihak,
      tipe: tipe ?? this.tipe,
      jumlahPokok: jumlahPokok ?? this.jumlahPokok,
      jumlahTerbayar: jumlahTerbayar ?? this.jumlahTerbayar,
      tanggalMulai: tanggalMulai ?? this.tanggalMulai,
      tanggalJatuhTempo: tanggalJatuhTempo ?? this.tanggalJatuhTempo,
      deskripsi: deskripsi ?? this.deskripsi,
      cicilanBulanan: cicilanBulanan ?? this.cicilanBulanan,
      tenorBulan: tenorBulan ?? this.tenorBulan,
    );
  }
}
