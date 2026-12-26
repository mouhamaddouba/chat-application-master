// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_table.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FileTableAdapter extends TypeAdapter<FileTable> {
  @override
  final int typeId = 7;

  @override
  FileTable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FileTable(
      name: fields[0] as String?,
      size: fields[1] as String?,
      url: fields[2] as String?,
      ext: fields[3] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, FileTable obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.size)
      ..writeByte(2)
      ..write(obj.url)
      ..writeByte(3)
      ..write(obj.ext);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FileTableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
