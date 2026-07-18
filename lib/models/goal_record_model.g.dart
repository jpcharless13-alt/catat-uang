// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_record_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GoalRecordAdapter extends TypeAdapter<GoalRecord> {
  @override
  final int typeId = 19;

  @override
  GoalRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GoalRecord(
      id: fields[0] as String,
      userId: fields[1] as String,
      goalId: fields[2] as String,
      nominal: fields[3] as double,
      catatan: fields[4] as String?,
      createdAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, GoalRecord obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.goalId)
      ..writeByte(3)
      ..write(obj.nominal)
      ..writeByte(4)
      ..write(obj.catatan)
      ..writeByte(5)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoalRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
