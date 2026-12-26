// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personal_table.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PersonalTableAdapter extends TypeAdapter<PersonalTable> {
  @override
  final int typeId = 3;

  @override
  PersonalTable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PersonalTable(
      sId: fields[0] as String?,
      name: fields[1] as String?,
      logo: fields[2] as String?,
      membersIds: (fields[5] as List).cast<String>(),
      userInfoTable: fields[3] as UserInfoTable?,
      newNotifications: fields[4] as int?,
      messageTableList: (fields[6] as List?)?.cast<MessagesTable>(),
    );
  }

  @override
  void write(BinaryWriter writer, PersonalTable obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.sId)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.logo)
      ..writeByte(3)
      ..write(obj.userInfoTable)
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
      other is PersonalTableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
