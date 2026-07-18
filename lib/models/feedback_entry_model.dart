// lib/models/feedback_entry_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart'; // Digunakan untuk menghasilkan ID unik

part 'feedback_entry_model.g.dart';

/// Model untuk merepresentasikan entri feedback dari pengguna
/// ketika mereka mengoreksi inferensi AI.
@HiveType(
    typeId:
        5) // Type ID unik untuk Hive (pastikan tidak bentrok dengan yang lain)
class FeedbackEntry {
  @HiveField(0)
  final String id; // ID unik untuk setiap entri feedback
  @HiveField(1)
  final String userId; // ID pengguna yang memberikan feedback
  @HiveField(2)
  final String originalSpokenText; // Teks asli yang diucapkan pengguna
  @HiveField(3)
  final String?
      aiInferredCategory; // Kategori yang AI tebak (opsional, mungkin AI tidak menebak)
  @HiveField(4)
  final String? userCorrectedCategory; // Kategori yang pengguna koreksi/pilih
  @HiveField(5)
  final String? aiInferredAccount; // Akun yang AI tebak (opsional)
  @HiveField(6)
  final String? userCorrectedAccount; // Akun yang pengguna koreksi (opsional)
  @HiveField(7)
  final String?
      originalAiResponse; // Respons mentah dari AI (untuk debugging/analisis)
  @HiveField(8)
  final DateTime timestamp; // Waktu feedback diberikan

  FeedbackEntry({
    required this.id,
    required this.userId,
    required this.originalSpokenText,
    this.aiInferredCategory,
    this.userCorrectedCategory,
    this.aiInferredAccount,
    this.userCorrectedAccount,
    this.originalAiResponse,
    required this.timestamp,
  });

  /// Factory constructor untuk membuat objek FeedbackEntry kosong atau default.
  factory FeedbackEntry.empty() {
    return FeedbackEntry(
      id: const Uuid().v4(),
      userId: 'default_user', // Placeholder untuk konteks satu pengguna
      originalSpokenText: '',
      timestamp: DateTime.now(),
    );
  }

  /// Metode untuk membuat salinan objek FeedbackEntry dengan beberapa field yang diperbarui.
  FeedbackEntry copyWith({
    String? id,
    String? userId, // Pastikan userId juga bisa di-copyWith
    String? originalSpokenText,
    String? aiInferredCategory,
    String? userCorrectedCategory,
    String? aiInferredAccount,
    String? userCorrectedAccount,
    String? originalAiResponse,
    DateTime? timestamp,
  }) {
    return FeedbackEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      originalSpokenText: originalSpokenText ?? this.originalSpokenText,
      aiInferredCategory: aiInferredCategory ?? this.aiInferredCategory,
      userCorrectedCategory:
          userCorrectedCategory ?? this.userCorrectedCategory,
      aiInferredAccount: aiInferredAccount ?? this.aiInferredAccount,
      userCorrectedAccount: userCorrectedAccount ?? this.userCorrectedAccount,
      originalAiResponse: originalAiResponse ?? this.originalAiResponse,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
