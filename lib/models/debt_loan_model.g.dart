// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_loan_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DebtLoanAdapter extends TypeAdapter<DebtLoan> {
  @override
  final int typeId = 6;

  @override
  DebtLoan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DebtLoan(
      id: fields[0] as String,
      userId: fields[1] as String,
      namaPihak: fields[2] as String,
      tipe: fields[3] as String,
      jumlahPokok: fields[4] as double,
      jumlahTerbayar: fields[5] as double,
      tanggalMulai: fields[6] as DateTime,
      tanggalJatuhTempo: fields[7] as DateTime?,
      deskripsi: fields[8] as String,
      cicilanBulanan: fields[9] as double?,
      tenorBulan: fields[10] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, DebtLoan obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.namaPihak)
      ..writeByte(3)
      ..write(obj.tipe)
      ..writeByte(4)
      ..write(obj.jumlahPokok)
      ..writeByte(5)
      ..write(obj.jumlahTerbayar)
      ..writeByte(6)
      ..write(obj.tanggalMulai)
      ..writeByte(7)
      ..write(obj.tanggalJatuhTempo)
      ..writeByte(8)
      ..write(obj.deskripsi)
      ..writeByte(9)
      ..write(obj.cicilanBulanan)
      ..writeByte(10)
      ..write(obj.tenorBulan);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebtLoanAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
