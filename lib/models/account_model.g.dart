// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AccountAdapter extends TypeAdapter<Account> {
  @override
  final int typeId = 3;

  @override
  Account read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Account(
      id: fields[0] as String,
      userId: fields[1] as String,
      namaAkun: fields[2] as String,
      tipeAkun: fields[3] as String,
      saldoAwal: fields[4] as double,
      saldoSaatIni: fields[5] as double,
      createdAt: fields[6] as DateTime,
      isActive: fields[7] as bool,
      accountType: fields[8] != null ? fields[8] as String : 'cash',
      icon: fields[9] != null ? fields[9] as String : 'account_balance_wallet',
    );
  }

  @override
  void write(BinaryWriter writer, Account obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.namaAkun)
      ..writeByte(3)
      ..write(obj.tipeAkun)
      ..writeByte(4)
      ..write(obj.saldoAwal)
      ..writeByte(5)
      ..write(obj.saldoSaatIni)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.isActive)
      ..writeByte(8)
      ..write(obj.accountType)
      ..writeByte(9)
      ..write(obj.icon);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccountAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
