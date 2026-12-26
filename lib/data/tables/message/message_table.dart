// ignore_for_file: overridden_fields
import 'package:chat_application/data/tables/replay/replay_table.dart';
import 'package:chat_application/data/tables/sender/sender_table.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:hive/hive.dart';

import '../files/file_table.dart';

part 'message_table.g.dart';

@HiveType(typeId: 6)
class MessagesTable extends MessagesEntity {
  @override
  @HiveField(0)
  final String? sId;

  @override
  @HiveField(1)
  String? chatId;

  @override
  @HiveField(2)
  final String? content;

  @override
  @HiveField(3)
  final String? createdDate;

  @HiveField(4)
  final SenderTable? senderTable;

  @HiveField(5)
  final List<ReplyTable>? replyTableList;

  @override
  @HiveField(6)
  String? status;

  @override
  @HiveField(7)
  List<String> likesList;

  @HiveField(8)
  FileTable? fileTable;

  @override
  @HiveField(9)
  String? contentType;

  MessagesTable(
      {this.sId,
      this.content,
      this.createdDate,
      this.senderTable,
      this.replyTableList,
      this.chatId,
      this.status,
      this.likesList = const [],
      this.contentType,
      this.fileTable})
      : super(
          senderEntity: senderTable,
          replyList: replyTableList ?? [],
          fileEntity: fileTable,
        );

  factory MessagesTable.fromMessageEntity(MessagesEntity messageEntity) {
    final replayTableList = messageEntity.replyList
        .map((e) => ReplyTable.fromReplyEntity(e))
        .toList();
    return MessagesTable(
        sId: messageEntity.sId,
        content: messageEntity.content,
        createdDate: messageEntity.createdDate,
        chatId: messageEntity.chatId,
        status: messageEntity.status,
        likesList: messageEntity.likesList,
        contentType: messageEntity.contentType,
        senderTable: SenderTable.fromSenderEntity(messageEntity.senderEntity!),
        replyTableList: replayTableList,
        fileTable: FileTable.fromFileEntity(messageEntity.fileEntity));
  }
}
