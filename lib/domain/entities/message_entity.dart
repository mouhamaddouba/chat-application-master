import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/replay_entity.dart';
import 'package:chat_application/domain/entities/sender_entity.dart';

class MessagesEntity {
  String? sId;
  String? chatId;
  SenderEntity? senderEntity;
  String? content;
  List<ReplayEntity> replyList;
  List<String> likesList;
  String? status;
  String? createdDate;
  FileEntity? fileEntity;
  String? contentType;

  MessagesEntity(
      {this.sId,
      this.chatId,
      this.senderEntity,
      this.content,
      this.replyList = const [],
      this.likesList = const [],
      this.status,
      this.contentType,
      this.fileEntity,
      this.createdDate});
}
