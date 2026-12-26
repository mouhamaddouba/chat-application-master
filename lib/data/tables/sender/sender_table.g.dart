// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sender_table.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SenderTableAdapter extends TypeAdapter<SenderTable> {
  @override
  final int typeId = 4;

  @override
  SenderTable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SenderTable(
      sId: fields[0] as String?,
      name: fields[1] as String?,
      img: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SenderTable obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.sId)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.img);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SenderTableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
