// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'category_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CategoryAdapter extends TypeAdapter<Category> {
  @override
  final int typeId = 7;

  @override
  Category read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Category(
      id: fields[0] as String,
      userId: fields[1] as String,
      namaKategori: fields[2] as String,
      tipeDefault: fields[3] as String,
      ikon: fields[4] as String,
      isUserDefined: fields[5] as bool,
      groupId: fields[6] as String?,
      isArchived: fields[7] as bool? ?? false, // backward compatible
    );
  }

  @override
  void write(BinaryWriter writer, Category obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.namaKategori)
      ..writeByte(3)
      ..write(obj.tipeDefault)
      ..writeByte(4)
      ..write(obj.ikon)
      ..writeByte(5)
      ..write(obj.isUserDefined)
      ..writeByte(6)
      ..write(obj.groupId)
      ..writeByte(7)
      ..write(obj.isArchived);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
