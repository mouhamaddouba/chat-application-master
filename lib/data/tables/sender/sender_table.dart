// ignore_for_file: overridden_fields
import 'package:chat_application/domain/entities/sender_entity.dart';
import 'package:hive/hive.dart';

part 'sender_table.g.dart';

@HiveType(typeId: 4)
class SenderTable extends SenderEntity {
  @override
  @HiveField(0)
  final String? sId;
  @override
  @HiveField(1)
  final String? name;
  @override
  @HiveField(2)
  final String? img;

  SenderTable({this.sId, this.name, this.img}) : super();

  factory SenderTable.fromSenderEntity(SenderEntity senderEntity) {
    return SenderTable(
        sId: senderEntity.sId, name: senderEntity.name, img: senderEntity.img);
  }
}
