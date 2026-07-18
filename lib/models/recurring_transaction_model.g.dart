// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_transaction_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RecurringTransactionAdapter extends TypeAdapter<RecurringTransaction> {
  @override
  final int typeId = 4;

  @override
  RecurringTransaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecurringTransaction(
      id: fields[0] as String,
      userId: fields[1] as String,
      type: fields[2] as String,
      kategori: fields[3] as String,
      nominal: fields[4] as double,
      deskripsi: fields[5] as String,
      frekuensi: fields[6] as String,
      tanggalMulai: fields[7] as DateTime,
      tanggalAkhir: fields[8] as DateTime?,
      fromAccountId: fields[9] as String?,
      toAccountId: fields[10] as String?,
      linkedGoalId: fields[11] as String?,
      nextDueDate: fields[12] as DateTime,
      debtLoanId: fields[13] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, RecurringTransaction obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.kategori)
      ..writeByte(4)
      ..write(obj.nominal)
      ..writeByte(5)
      ..write(obj.deskripsi)
      ..writeByte(6)
      ..write(obj.frekuensi)
      ..writeByte(7)
      ..write(obj.tanggalMulai)
      ..writeByte(8)
      ..write(obj.tanggalAkhir)
      ..writeByte(9)
      ..write(obj.fromAccountId)
      ..writeByte(10)
      ..write(obj.toAccountId)
      ..writeByte(11)
      ..write(obj.linkedGoalId)
      ..writeByte(12)
      ..write(obj.nextDueDate)
      ..writeByte(13)
      ..write(obj.debtLoanId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecurringTransactionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
