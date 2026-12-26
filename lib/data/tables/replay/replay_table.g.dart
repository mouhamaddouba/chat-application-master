// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'replay_table.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReplyTableAdapter extends TypeAdapter<ReplyTable> {
  @override
  final int typeId = 5;

  @override
  ReplyTable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReplyTable(
      senderTable: fields[3] as SenderTable?,
      sId: fields[0] as String?,
      content: fields[1] as String?,
      createdDate: fields[2] as String?,
      likeList: (fields[4] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, ReplyTable obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.sId)
      ..writeByte(1)
      ..write(obj.content)
      ..writeByte(2)
      ..write(obj.createdDate)
      ..writeByte(3)
      ..write(obj.senderTable)
      ..writeByte(4)
      ..write(obj.likeList);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReplyTableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
