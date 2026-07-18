// lib/models/persona_model.dart

import 'package:hive/hive.dart';

part 'persona_model.g.dart';

@HiveType(typeId: 15)
class UserPersona {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String personaType; // 'genz', 'ayah', 'ibu'

  @HiveField(3)
  final String? customName;

  @HiveField(4)
  final DateTime? createdAt;

  @HiveField(5)
  final DateTime? updatedAt;

  UserPersona({
    required this.id,
    required this.userId,
    required this.personaType,
    this.customName,
    this.createdAt,
    this.updatedAt,
  });

  UserPersona.empty()
      : id = '',
        userId = '',
        personaType = 'genz',
        customName = null,
        createdAt = null,
        updatedAt = null;

  UserPersona copyWith({
    String? id,
    String? userId,
    String? personaType,
    String? customName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserPersona(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      personaType: personaType ?? this.personaType,
      customName: customName ?? this.customName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory UserPersona.fromJson(Map<String, dynamic> json) {
    return UserPersona(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      personaType: json['persona_type'] ?? 'genz',
      customName: json['custom_name'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'persona_type': personaType,
      'custom_name': customName,
    };
  }

  /// Get persona display name
  String get displayName {
    switch (personaType) {
      case 'genz':
        return 'Gen Z';
      case 'ayah':
        return 'Ayah';
      case 'ibu':
        return 'Ibu';
      default:
        return 'Gen Z';
    }
  }

  /// Get persona emoji
  String get emoji {
    switch (personaType) {
      case 'genz':
        return '👾';
      case 'ayah':
        return '👨';
      case 'ibu':
        return '👩';
      default:
        return '👾';
    }
  }

  /// Get persona description
  String get description {
    switch (personaType) {
      case 'genz':
        return 'Mahasiswa atau fresh graduate, mulai belajar atur uang.';
      case 'ayah':
        return 'Kepala keluarga, fokus investasi & proteksi.';
      case 'ibu':
        return 'Atur belanja harian, tagihan, & kebutuhan keluarga.';
      default:
        return '';
    }
  }
}

/// Model untuk insight harian
class DailyInsight {
  final String persona;
  final String insight;
  final String mood;
  final String? action;
  final String? date;
  final bool cached;

  DailyInsight({
    required this.persona,
    required this.insight,
    required this.mood,
    this.action,
    this.date,
    this.cached = false,
  });

  factory DailyInsight.fromJson(Map<String, dynamic> json) {
    return DailyInsight(
      persona: json['persona'] ?? 'genz',
      insight: json['insight'] ?? '',
      mood: json['mood'] ?? '',
      action: json['action'],
      date: json['date'],
      cached: json['cached'] ?? false,
    );
  }

  /// Get mood icon
  String get moodEmoji {
    if (mood.contains('positive') || mood.contains('celebrating') || mood.contains('approving')) {
      return '😊';
    } else if (mood.contains('warning') || mood.contains('alert') || mood.contains('cautious')) {
      return '⚠️';
    } else if (mood.contains('tight') || mood.contains('concerned')) {
      return '😰';
    } else if (mood.contains('playful') || mood.contains('sarcastic')) {
      return '😏';
    } else if (mood.contains('warm') || mood.contains('gentle')) {
      return '💖';
    }
    return '💡';
  }
}

/// Model untuk preview notifikasi
class NotificationPreview {
  final String trigger;
  final String title;
  final String body;

  NotificationPreview({
    required this.trigger,
    required this.title,
    required this.body,
  });

  factory NotificationPreview.fromJson(Map<String, dynamic> json) {
    return NotificationPreview(
      trigger: json['trigger'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
    );
  }

  /// Get trigger display name
  String get triggerLabel {
    switch (trigger) {
      case 'budget_over':
        return 'Budget Over';
      case 'tagihan_reminder':
        return 'Tagihan Jatuh Tempo';
      case 'no_spend_day':
        return 'No-Spend Day';
      case 'gajian':
        return 'Gajian';
      case 'weekly_recap':
        return 'Recap Mingguan';
      default:
        return trigger;
    }
  }
}
