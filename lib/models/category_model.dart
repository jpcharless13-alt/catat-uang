// lib/models/category_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart'; // Digunakan untuk menghasilkan ID unik

part 'category_model.g.dart';

/// Model untuk merepresentasikan kategori transaksi (misal: Makanan, Transportasi).
/// Ini akan mendukung kategori default (seed) dan kategori buatan pengguna.
@HiveType(typeId: 7) // Type ID unik untuk Hive
class Category {
  @HiveField(0)
  final String id; // ID unik untuk setiap kategori
  @HiveField(1)
  final String
      userId; // ID pengguna yang memiliki kategori ini (jika multi-user)
  @HiveField(2)
  final String
      namaKategori; // Nama kategori, contoh: "Makanan & Minuman", "Kebutuhan Dapur"
  @HiveField(3)
  final String
      tipeDefault; // Tipe default: 'pemasukan', 'pengeluaran', 'utang', 'piutang'
  @HiveField(4)
  final String
      ikon; // Nama ikon untuk kategori (misal: 'fastfood', 'directions_car')
  @HiveField(5)
  final bool
      isUserDefined; // Menandakan apakah kategori ini dibuat oleh pengguna
  @HiveField(6)
  final String? groupId; // ID grup kategori (opsional)
  @HiveField(7)
  final bool isArchived; // Archive policy: hide from picker, keep in transactions

  Category({
    required this.id,
    required this.userId,
    required this.namaKategori,
    required this.tipeDefault,
    this.ikon = 'category', // Ikon default
    this.isUserDefined = false,
    this.groupId,
    this.isArchived = false,
  });

  /// Factory constructor untuk membuat objek Category kosong atau default.
  factory Category.empty() {
    return Category(
      id: const Uuid().v4(),
      userId: 'default_user', // Placeholder untuk konteks satu pengguna
      namaKategori: '',
      tipeDefault: 'pengeluaran', // Tipe default
      ikon: 'category',
      isUserDefined:
          true, // Kategori kosong/default dianggap buatan user untuk diedit
      groupId: null,
    );
  }

  /// Metode untuk membuat salinan objek Category dengan beberapa field yang diperbarui.
  Category copyWith({
    String? id,
    String? userId,
    String? namaKategori,
    String? tipeDefault,
    String? ikon,
    bool? isUserDefined,
    String? groupId,
    bool? isArchived,
  }) {
    return Category(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      namaKategori: namaKategori ?? this.namaKategori,
      tipeDefault: tipeDefault ?? this.tipeDefault,
      ikon: ikon ?? this.ikon,
      isUserDefined: isUserDefined ?? this.isUserDefined,
      groupId: groupId ?? this.groupId,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
