// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline-event_queue_table.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OfflineEventsQueueTableAdapter
    extends TypeAdapter<OfflineEventsQueueTable> {
  @override
  final int typeId = 9;

  @override
  OfflineEventsQueueTable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OfflineEventsQueueTable(
      id: fields[0] as int?,
      type: fields[1] as String?,
      status: fields[2] as String?,
      data: fields[3] as dynamic,
    );
  }

  @override
  void write(BinaryWriter writer, OfflineEventsQueueTable obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.status)
      ..writeByte(3)
      ..write(obj.data);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OfflineEventsQueueTableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
