// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_info_table.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserInfoTableAdapter extends TypeAdapter<UserInfoTable> {
  @override
  final int typeId = 2;

  @override
  UserInfoTable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserInfoTable(
      sId: fields[0] as String?,
      name: fields[1] as String?,
      lastSeen: fields[4] as String?,
      status: fields[2] as bool?,
      workingStatus: fields[3] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, UserInfoTable obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.sId)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.status)
      ..writeByte(3)
      ..write(obj.workingStatus)
      ..writeByte(4)
      ..write(obj.lastSeen);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserInfoTableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
