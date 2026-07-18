// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_group_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CategoryGroupAdapter extends TypeAdapter<CategoryGroup> {
  @override
  final int typeId = 17;

  @override
  CategoryGroup read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CategoryGroup(
      id: fields[0] as String,
      userId: fields[1] as String,
      nama: fields[2] as String,
      icon: fields[3] as String,
      tipe: fields[4] as String,
      createdAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CategoryGroup obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.nama)
      ..writeByte(3)
      ..write(obj.icon)
      ..writeByte(4)
      ..write(obj.tipe)
      ..writeByte(5)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryGroupAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
