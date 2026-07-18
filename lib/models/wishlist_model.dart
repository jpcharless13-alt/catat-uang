// lib/models/wishlist_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'wishlist_model.g.dart';

/// Model untuk merepresentasikan wishlist barang yang ingin dibeli.
@HiveType(typeId: 18)
class Wishlist {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final String nama;
  @HiveField(3)
  final double? targetHarga;
  @HiveField(4)
  final String? deskripsi;
  @HiveField(5)
  final String? linkUrl;
  @HiveField(6)
  final String status; // 'wanted', 'bought', 'cancelled'
  @HiveField(7)
  final DateTime createdAt;
  @HiveField(8)
  final DateTime updatedAt;

  Wishlist({
    required this.id,
    required this.userId,
    required this.nama,
    this.targetHarga,
    this.deskripsi,
    this.linkUrl,
    this.status = 'wanted',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Wishlist.empty() {
    final now = DateTime.now();
    return Wishlist(
      id: const Uuid().v4(),
      userId: 'default_user',
      nama: '',
      targetHarga: null,
      deskripsi: null,
      linkUrl: null,
      status: 'wanted',
      createdAt: now,
      updatedAt: now,
    );
  }

  factory Wishlist.fromJson(Map<String, dynamic> json) {
    return Wishlist(
      id: json['id'] as String? ?? const Uuid().v4(),
      userId: json['user_id'] as String? ?? 'default_user',
      nama: json['nama'] as String? ?? '',
      targetHarga: json['target_harga'] != null
          ? (json['target_harga'] as num).toDouble()
          : null,
      deskripsi: json['deskripsi'] as String?,
      linkUrl: json['link_url'] as String?,
      status: json['status'] as String? ?? 'wanted',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Wishlist copyWith({
    String? id,
    String? userId,
    String? nama,
    double? targetHarga,
    String? deskripsi,
    String? linkUrl,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Wishlist(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nama: nama ?? this.nama,
      targetHarga: targetHarga ?? this.targetHarga,
      deskripsi: deskripsi ?? this.deskripsi,
      linkUrl: linkUrl ?? this.linkUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
