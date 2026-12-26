// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_table.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MessagesTableAdapter extends TypeAdapter<MessagesTable> {
  @override
  final int typeId = 6;

  @override
  MessagesTable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MessagesTable(
      sId: fields[0] as String?,
      content: fields[2] as String?,
      createdDate: fields[3] as String?,
      senderTable: fields[4] as SenderTable?,
      replyTableList: (fields[5] as List?)?.cast<ReplyTable>(),
      chatId: fields[1] as String?,
      status: fields[6] as String?,
      likesList: (fields[7] as List).cast<String>(),
      contentType: fields[9] as String?,
      fileTable: fields[8] as FileTable?,
    );
  }

  @override
  void write(BinaryWriter writer, MessagesTable obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.sId)
      ..writeByte(1)
      ..write(obj.chatId)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.createdDate)
      ..writeByte(4)
      ..write(obj.senderTable)
      ..writeByte(5)
      ..write(obj.replyTableList)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.likesList)
      ..writeByte(8)
      ..write(obj.fileTable)
      ..writeByte(9)
      ..write(obj.contentType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessagesTableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
