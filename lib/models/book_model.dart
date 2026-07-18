// lib/models/book_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'book_model.g.dart';

/// Model untuk merepresentasikan buku akun (multi-buku).
/// User bisa punya beberapa "buku" untuk bisnis berbeda.
@HiveType(typeId: 16)
class AccountBook {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final String nama;
  @HiveField(3)
  final String icon;
  @HiveField(4)
  final String? deskripsi;
  @HiveField(5)
  final bool isDefault;
  @HiveField(6)
  final DateTime createdAt;
  @HiveField(7)
  final DateTime updatedAt;

  AccountBook({
    required this.id,
    required this.userId,
    required this.nama,
    this.icon = 'book',
    this.deskripsi,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AccountBook.empty() {
    final now = DateTime.now();
    return AccountBook(
      id: const Uuid().v4(),
      userId: 'default_user',
      nama: '',
      icon: 'book',
      deskripsi: null,
      isDefault: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory AccountBook.fromJson(Map<String, dynamic> json) {
    return AccountBook(
      id: json['id'] as String? ?? const Uuid().v4(),
      userId: json['user_id'] as String? ?? 'default_user',
      nama: json['nama'] as String? ?? '',
      icon: json['icon'] as String? ?? 'book',
      deskripsi: json['deskripsi'] as String?,
      isDefault: json['is_default'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  AccountBook copyWith({
    String? id,
    String? userId,
    String? nama,
    String? icon,
    String? deskripsi,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AccountBook(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nama: nama ?? this.nama,
      icon: icon ?? this.icon,
      deskripsi: deskripsi ?? this.deskripsi,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
