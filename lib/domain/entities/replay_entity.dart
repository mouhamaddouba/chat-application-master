import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/sender_entity.dart';

class ReplayEntity {
  SenderEntity? senderEntity;
  String? content;
  String? contentType;
  FileEntity? fileEntity;
  List<String> likeList;
  String? sId;
  String? createdDate;

  ReplayEntity(
      {this.senderEntity,
      this.content,
      this.likeList = const [],
      this.sId,
      this.contentType,
      this.fileEntity,
      this.createdDate});
}
