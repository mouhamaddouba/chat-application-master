import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'personal_entity.dart';

class NewReplayParams {
  final String discussionId;
  final bool isGroup;
  final GroupEntity? group;
  final PersonalEntity? personal;
  final String content;
  final FileEntity? file;

  NewReplayParams(
      {required this.discussionId,
      required this.isGroup,
      this.group,
      this.personal,
      this.file,
      required this.content});
}
