// lib/models/transaction_model.dart

import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

part 'transaction_model.g.dart';

/// Model untuk merepresentasikan satu transaksi keuangan (pemasukan, pengeluaran, utang, piutang).
@HiveType(typeId: 0)
class Transaction {
  @HiveField(0)
  final String id; // ID unik transaksi
  @HiveField(1)
  final String
      type; // Tipe transaksi: 'pemasukan', 'pengeluaran', 'utang', 'piutang'
  @HiveField(2)
  final String kategori; // Kategori transaksi (misal: 'Makanan', 'Gaji')
  @HiveField(3)
  final double nominal; // Jumlah nominal transaksi
  @HiveField(4)
  final String deskripsi; // Deskripsi singkat transaksi
  @HiveField(5)
  final DateTime timestamp; // Waktu transaksi dicatat

  // Field baru untuk integrasi dengan model lain
  @HiveField(6)
  final String?
      debtLoanId; // ID referensi ke DebtLoan jika ini adalah transaksi utang/piutang
  @HiveField(7)
  final String?
      fromAccountId; // ID akun asal uang (misal: "Cash Dompet", "Bank A")
  @HiveField(8)
  final String?
      toAccountId; // ID akun tujuan uang (misal: "Bank B", "E-Wallet")

  // Field yang dipindahkan/dihapus dari Transaction model
  // @HiveField(6) final bool isCicilan;
  // @HiveField(7) final double? totalCicilan;
  // @HiveField(8) final int? bulanCicilan;
  // @HiveField(9) final double? cicilanBulanan;
  // @HiveField(10) final List<String>? tags; // Tags bisa dipertimbangkan untuk dipindahkan ke model terpisah jika kompleks
  // @HiveField(11) final bool isNewLoan;
  // @HiveField(12) final DateTime? tanggalJatuhTempo;

  @HiveField(9) // Type ID yang disesuaikan
  final String? linkedGoalId; // ID tujuan finansial jika terkait (opsional)
  @HiveField(10) // Type ID yang disesuaikan
  final List<String>? tags; // Tags tetap di sini untuk kesederhanaan

  Transaction({
    required this.id,
    required this.type,
    required this.kategori,
    required this.nominal,
    required this.deskripsi,
    required this.timestamp,
    this.debtLoanId,
    this.fromAccountId,
    this.toAccountId,
    this.linkedGoalId,
    this.tags,
  });

  /// Factory constructor untuk membuat objek Transaction dari JSON (misal: dari respons AI).
  factory Transaction.fromJson(Map<String, dynamic> json, {int? indexInBatch}) {
    final uniqueId =
        '${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(99999)}';

    final now = DateTime.now();
    // Menyesuaikan timestamp untuk transaksi batch agar urutannya logis
    final adjustedTimestamp = indexInBatch != null
        ? now.add(Duration(milliseconds: indexInBatch * 10))
        : now;

    return Transaction(
      id: uniqueId,
      type: json['type'] as String? ?? 'pengeluaran',
      kategori: json['kategori'] as String? ?? '',
      nominal: (json['nominal'] as num?)?.toDouble() ?? 0.0,
      deskripsi: json['deskripsi'] as String? ?? '',
      timestamp: adjustedTimestamp,
      debtLoanId: json['debtLoanId'] as String?,
      fromAccountId: json['fromAccountId'] as String?,
      toAccountId: json['toAccountId'] as String?,
      linkedGoalId: json['linkedGoalId'] as String?,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    );
  }

  /// Factory constructor untuk membuat objek Transaction kosong atau default.
  Transaction.empty()
      : id = '',
        type = 'pengeluaran',
        kategori = '',
        nominal = 0.0,
        deskripsi = '',
        timestamp = DateTime.now(),
        debtLoanId = null,
        fromAccountId = null,
        toAccountId = null,
        linkedGoalId = null,
        tags = [];

  /// Metode untuk membuat salinan objek Transaction dengan beberapa field yang diperbarui.
  Transaction copyWith({
    String? id,
    String? type,
    String? kategori,
    double? nominal,
    String? deskripsi,
    DateTime? timestamp,
    String? debtLoanId,
    String? fromAccountId,
    String? toAccountId,
    ValueGetter<String?>?
        linkedGoalId, // Menggunakan ValueGetter untuk nullability
    List<String>? tags,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      kategori: kategori ?? this.kategori,
      nominal: nominal ?? this.nominal,
      deskripsi: deskripsi ?? this.deskripsi,
      timestamp: timestamp ?? this.timestamp,
      debtLoanId: debtLoanId ?? this.debtLoanId,
      fromAccountId: fromAccountId ?? this.fromAccountId,
      toAccountId: toAccountId ?? this.toAccountId,
      linkedGoalId: linkedGoalId != null ? linkedGoalId() : this.linkedGoalId,
      tags: tags ?? this.tags,
    );
  }
}
