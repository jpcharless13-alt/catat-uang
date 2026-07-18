// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'safe_balance_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SaldoAmanConfigAdapter extends TypeAdapter<SaldoAmanConfig> {
  @override
  final int typeId = 8;

  @override
  SaldoAmanConfig read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SaldoAmanConfig(
      id: fields[0] as String,
      tanggalMasukUang: fields[1] as DateTime?,
      targetTabungan: fields[2] as double,
      tagihanWajib: (fields[3] as List).cast<Tagihan>(),
      isActive: fields[4] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, SaldoAmanConfig obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.tanggalMasukUang)
      ..writeByte(2)
      ..write(obj.targetTabungan)
      ..writeByte(3)
      ..write(obj.tagihanWajib)
      ..writeByte(4)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaldoAmanConfigAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TagihanAdapter extends TypeAdapter<Tagihan> {
  @override
  final int typeId = 9;

  @override
  Tagihan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Tagihan(
      id: fields[0] as String,
      nama: fields[1] as String,
      nominal: fields[2] as double,
      tanggalJatuhTempo: fields[3] as DateTime?,
      sudahDibayar: fields[4] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Tagihan obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nama)
      ..writeByte(2)
      ..write(obj.nominal)
      ..writeByte(3)
      ..write(obj.tanggalJatuhTempo)
      ..writeByte(4)
      ..write(obj.sudahDibayar);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TagihanAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
