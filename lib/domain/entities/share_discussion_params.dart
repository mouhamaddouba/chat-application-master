import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'file_entity.dart';
import 'group_entitiy.dart';

class ShareDiscussionParams {
  final MessagesEntity messages;
  final bool isGroup;
  final GroupEntity group;
  final PersonalEntity personal;
  final FileEntity? file;

  ShareDiscussionParams(
      {required this.messages,
      required this.isGroup,
      required this.group,
      required this.file,
      required this.personal});
}
