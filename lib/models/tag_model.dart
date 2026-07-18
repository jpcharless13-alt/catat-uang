// lib/models/tag_model.dart

import 'package:hive/hive.dart';

part 'tag_model.g.dart';

@HiveType(typeId: 12)
class Tag {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String nama;

  @HiveField(3)
  final bool isPinned;

  @HiveField(4)
  final DateTime? lastUsedAt;

  @HiveField(5)
  final DateTime? createdAt;

  // Field tambahan dari join stats (tidak di-persist ke Hive)
  final int transactionCount;
  final double totalNominal;

  Tag({
    required this.id,
    required this.userId,
    required this.nama,
    this.isPinned = false,
    this.lastUsedAt,
    this.createdAt,
    this.transactionCount = 0,
    this.totalNominal = 0.0,
  });

  Tag.empty()
      : id = '',
        userId = '',
        nama = '',
        isPinned = false,
        lastUsedAt = null,
        createdAt = null,
        transactionCount = 0,
        totalNominal = 0.0;

  Tag copyWith({
    String? id,
    String? userId,
    String? nama,
    bool? isPinned,
    DateTime? lastUsedAt,
    DateTime? createdAt,
    int? transactionCount,
    double? totalNominal,
  }) {
    return Tag(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nama: nama ?? this.nama,
      isPinned: isPinned ?? this.isPinned,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      createdAt: createdAt ?? this.createdAt,
      transactionCount: transactionCount ?? this.transactionCount,
      totalNominal: totalNominal ?? this.totalNominal,
    );
  }

  factory Tag.fromJson(Map<String, dynamic> json) {
    return Tag(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      nama: json['nama'] ?? '',
      isPinned: json['is_pinned'] ?? false,
      lastUsedAt: json['last_used_at'] != null
          ? DateTime.tryParse(json['last_used_at'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      transactionCount: json['transaction_count'] ?? 0,
      totalNominal: (json['total_nominal'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'nama': nama,
      'is_pinned': isPinned,
    };
  }
}
