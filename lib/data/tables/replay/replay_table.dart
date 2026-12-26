// ignore_for_file: overridden_fields
import 'package:chat_application/data/tables/sender/sender_table.dart';
import 'package:hive/hive.dart';
import '../../../domain/entities/replay_entity.dart';

part 'replay_table.g.dart';

@HiveType(typeId: 5)
class ReplyTable extends ReplayEntity {
  @override
  @HiveField(0)
  final String? sId;

  @override
  @HiveField(1)
  final String? content;

  @override
  @HiveField(2)
  final String? createdDate;

  @HiveField(3)
  final SenderTable? senderTable;

  @override
  @HiveField(4)
  List<String> likeList;

  ReplyTable(
      {this.senderTable,
      this.sId,
      this.content,
      this.createdDate,
      this.likeList = const []})
      : super(
          senderEntity: senderTable,
        );

  factory ReplyTable.fromReplyEntity(ReplayEntity replyEntity) {
    return ReplyTable(
        sId: replyEntity.sId,
        content: replyEntity.content,
        createdDate: replyEntity.createdDate,
        likeList: replyEntity.likeList,
        senderTable: SenderTable.fromSenderEntity(replyEntity.senderEntity!));
  }
}
