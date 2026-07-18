// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_entry_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FeedbackEntryAdapter extends TypeAdapter<FeedbackEntry> {
  @override
  final int typeId = 5;

  @override
  FeedbackEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FeedbackEntry(
      id: fields[0] as String,
      userId: fields[1] as String,
      originalSpokenText: fields[2] as String,
      aiInferredCategory: fields[3] as String?,
      userCorrectedCategory: fields[4] as String?,
      aiInferredAccount: fields[5] as String?,
      userCorrectedAccount: fields[6] as String?,
      originalAiResponse: fields[7] as String?,
      timestamp: fields[8] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, FeedbackEntry obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.originalSpokenText)
      ..writeByte(3)
      ..write(obj.aiInferredCategory)
      ..writeByte(4)
      ..write(obj.userCorrectedCategory)
      ..writeByte(5)
      ..write(obj.aiInferredAccount)
      ..writeByte(6)
      ..write(obj.userCorrectedAccount)
      ..writeByte(7)
      ..write(obj.originalAiResponse)
      ..writeByte(8)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeedbackEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
