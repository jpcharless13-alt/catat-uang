// lib/models/goal_record_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'goal_record_model.g.dart';

/// Model untuk riwayat setoran ke tujuan finansial.
@HiveType(typeId: 19)
class GoalRecord {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final String goalId;
  @HiveField(3)
  final double nominal;
  @HiveField(4)
  final String? catatan;
  @HiveField(5)
  final DateTime createdAt;

  GoalRecord({
    required this.id,
    required this.userId,
    required this.goalId,
    required this.nominal,
    this.catatan,
    required this.createdAt,
  });

  factory GoalRecord.empty() {
    return GoalRecord(
      id: const Uuid().v4(),
      userId: 'default_user',
      goalId: '',
      nominal: 0,
      catatan: null,
      createdAt: DateTime.now(),
    );
  }

  factory GoalRecord.fromJson(Map<String, dynamic> json) {
    return GoalRecord(
      id: json['id'] as String? ?? const Uuid().v4(),
      userId: json['user_id'] as String? ?? 'default_user',
      goalId: json['goal_id'] as String? ?? '',
      nominal: (json['nominal'] as num?)?.toDouble() ?? 0,
      catatan: json['catatan'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  GoalRecord copyWith({
    String? id,
    String? userId,
    String? goalId,
    double? nominal,
    String? catatan,
    DateTime? createdAt,
  }) {
    return GoalRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      goalId: goalId ?? this.goalId,
      nominal: nominal ?? this.nominal,
      catatan: catatan ?? this.catatan,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
