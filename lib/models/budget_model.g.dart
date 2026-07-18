// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BudgetAdapter extends TypeAdapter<Budget> {
  @override
  final int typeId = 1;

  @override
  Budget read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Budget(
      id: fields[0] as String,
      kategori: fields[1] as String,
      totalAnggaran: fields[2] as double,
      periode: fields[3] as String,
      tanggalMulai: fields[4] as DateTime,
      userId: fields[5] as String,
      periodType: fields[6] as String?,
      flexibilityPercent: fields[7] as double?,
      allowCarryOver: fields[8] as bool?,
      maxCarryOverAmount: fields[9] as double?,
      notificationEnabled: fields[10] as bool?,
      categoryId: fields[11] as String?,
      bookId: fields[12] as String?,
      carryOverAmount: fields[13] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, Budget obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.kategori)
      ..writeByte(2)
      ..write(obj.totalAnggaran)
      ..writeByte(3)
      ..write(obj.periode)
      ..writeByte(4)
      ..write(obj.tanggalMulai)
      ..writeByte(5)
      ..write(obj.userId)
      ..writeByte(6)
      ..write(obj.periodType)
      ..writeByte(7)
      ..write(obj.flexibilityPercent)
      ..writeByte(8)
      ..write(obj.allowCarryOver)
      ..writeByte(9)
      ..write(obj.maxCarryOverAmount)
      ..writeByte(10)
      ..write(obj.notificationEnabled)
      ..writeByte(11)
      ..write(obj.categoryId)
      ..writeByte(12)
      ..write(obj.bookId)
      ..writeByte(13)
      ..write(obj.carryOverAmount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
