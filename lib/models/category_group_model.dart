// lib/models/category_group_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'category_group_model.g.dart';

/// Model untuk mengelompokkan kategori.
@HiveType(typeId: 17)
class CategoryGroup {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final String nama;
  @HiveField(3)
  final String icon;
  @HiveField(4)
  final String tipe; // 'pemasukan' atau 'pengeluaran'
  @HiveField(5)
  final DateTime createdAt;

  CategoryGroup({
    required this.id,
    required this.userId,
    required this.nama,
    this.icon = 'folder',
    this.tipe = 'pengeluaran',
    required this.createdAt,
  });

  factory CategoryGroup.empty() {
    return CategoryGroup(
      id: const Uuid().v4(),
      userId: 'default_user',
      nama: '',
      icon: 'folder',
      tipe: 'pengeluaran',
      createdAt: DateTime.now(),
    );
  }

  factory CategoryGroup.fromJson(Map<String, dynamic> json) {
    return CategoryGroup(
      id: json['id'] as String? ?? const Uuid().v4(),
      userId: json['user_id'] as String? ?? 'default_user',
      nama: json['nama'] as String? ?? '',
      icon: json['icon'] as String? ?? 'folder',
      tipe: json['tipe'] as String? ?? 'pengeluaran',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  CategoryGroup copyWith({
    String? id,
    String? userId,
    String? nama,
    String? icon,
    String? tipe,
    DateTime? createdAt,
  }) {
    return CategoryGroup(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nama: nama ?? this.nama,
      icon: icon ?? this.icon,
      tipe: tipe ?? this.tipe,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
