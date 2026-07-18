// lib/models/account_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart'; // Digunakan untuk menghasilkan ID unik

part 'account_model.g.dart';

/// Model untuk merepresentasikan akun keuangan pengguna (misal: bank, tunai, e-wallet).
@HiveType(typeId: 3) // Type ID unik untuk Hive
class Account {
  @HiveField(0)
  final String id; // ID unik untuk setiap akun
  @HiveField(1)
  final String userId; // ID pengguna yang memiliki akun ini
  @HiveField(2)
  final String
      namaAkun; // Nama akun, contoh: "Mandiri Tabungan", "Cash Dompet", "Gopay"
  @HiveField(3)
  final String
      tipeAkun; // Tipe akun, contoh: "Bank", "Cash", "E-Wallet", "Credit Card"
  @HiveField(4)
  final double saldoAwal; // Saldo awal saat akun dibuat
  @HiveField(5)
  final double saldoSaatIni; // Saldo terkini, akan diperbarui secara otomatis
  @HiveField(6)
  final DateTime createdAt; // Waktu akun dibuat
  @HiveField(7)
  final bool isActive; // Status akun aktif atau tidak
  @HiveField(8)
  final String accountType; // Tipe akun detail: cash, credit_card, virtual, deposit, investment, loan, receivable, other
  @HiveField(9)
  final String icon; // Nama icon (Material Icons name)

  Account({
    required this.id,
    required this.userId,
    required this.namaAkun,
    required this.tipeAkun,
    required this.saldoAwal,
    required this.saldoSaatIni,
    required this.createdAt,
    this.isActive = true,
    this.accountType = 'cash',
    this.icon = 'account_balance_wallet',
  });

  /// Factory constructor untuk membuat objek Account kosong atau default.
  factory Account.empty() {
    return Account(
      id: const Uuid().v4(), // Menghasilkan ID unik baru
      userId: 'default_user', // Placeholder untuk konteks satu pengguna
      namaAkun: '',
      tipeAkun: 'Cash', // Tipe default
      saldoAwal: 0.0,
      saldoSaatIni: 0.0,
      createdAt: DateTime.now(),
      isActive: true,
      accountType: 'cash',
      icon: 'account_balance_wallet',
    );
  }

  /// Cek apakah akun ini termasuk aset (positif) atau hutang (negatif).
  bool get isAsset => ['cash', 'credit_card', 'virtual', 'deposit', 'investment', 'savings', 'tabungan', 'other'].contains(accountType);
  bool get isDebt => ['loan', 'receivable'].contains(accountType);

  /// Metode untuk membuat salinan objek Account dengan beberapa field yang diperbarui.
  Account copyWith({
    String? id,
    String? userId,
    String? namaAkun,
    String? tipeAkun,
    double? saldoAwal,
    double? saldoSaatIni,
    DateTime? createdAt,
    bool? isActive,
    String? accountType,
    String? icon,
  }) {
    return Account(
      id: id ?? this.id,
      userId: userId ?? this.userId, // Pastikan userId juga bisa di-copyWith
      namaAkun: namaAkun ?? this.namaAkun,
      tipeAkun: tipeAkun ?? this.tipeAkun,
      saldoAwal: saldoAwal ?? this.saldoAwal,
      saldoSaatIni: saldoSaatIni ?? this.saldoSaatIni,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      accountType: accountType ?? this.accountType,
      icon: icon ?? this.icon,
    );
  }
}
