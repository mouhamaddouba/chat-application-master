import 'package:chat_application/domain/entities/personal_entity.dart';

import 'group_entitiy.dart';

class ChangeMessageStatusParams {
  final bool isGroup;
  final GroupEntity? group;
  final PersonalEntity? personal;
  final String status;
  final String discussionId;

  ChangeMessageStatusParams(
      {required this.isGroup,
      this.group,
      this.personal,
      required this.status,
      required this.discussionId});
}
