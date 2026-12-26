// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_table.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GroupTableAdapter extends TypeAdapter<GroupTable> {
  @override
  final int typeId = 1;

  @override
  GroupTable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GroupTable(
      sId: fields[0] as String?,
      name: fields[1] as String?,
      description: fields[2] as String?,
      logo: fields[3] as String?,
      membersIds: (fields[5] as List).cast<String>(),
      newNotifications: fields[4] as int?,
      messageTableList: (fields[6] as List?)?.cast<MessagesTable>(),
    );
  }

  @override
  void write(BinaryWriter writer, GroupTable obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.sId)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.logo)
      ..writeByte(4)
      ..write(obj.newNotifications)
      ..writeByte(5)
      ..write(obj.membersIds)
      ..writeByte(6)
      ..write(obj.messageTableList);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GroupTableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
