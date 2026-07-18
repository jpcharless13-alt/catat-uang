// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'financial_goal_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FinancialGoalAdapter extends TypeAdapter<FinancialGoal> {
  @override
  final int typeId = 2;

  @override
  FinancialGoal read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FinancialGoal(
      id: fields[0] as String,
      namaTujuan: fields[1] as String,
      targetNominal: fields[2] as double,
      danaTerkumpul: fields[3] as double,
      targetTanggal: fields[4] as DateTime,
      deskripsiTujuan: fields[5] as String?,
      prioritas: fields[6] as int?,
      displayHome: fields[7] as bool? ?? true,
      accountId: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, FinancialGoal obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.namaTujuan)
      ..writeByte(2)
      ..write(obj.targetNominal)
      ..writeByte(3)
      ..write(obj.danaTerkumpul)
      ..writeByte(4)
      ..write(obj.targetTanggal)
      ..writeByte(5)
      ..write(obj.deskripsiTujuan)
      ..writeByte(6)
      ..write(obj.prioritas)
      ..writeByte(7)
      ..write(obj.displayHome)
      ..writeByte(8)
      ..write(obj.accountId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinancialGoalAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
