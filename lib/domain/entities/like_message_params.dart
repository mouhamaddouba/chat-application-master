import 'package:chat_application/domain/entities/personal_entity.dart';

import 'group_entitiy.dart';

class LikeMessageParams {
  final bool isGroup;
  final GroupEntity group;
  final PersonalEntity personal;
  final String type;
  final String discussionId;

  LikeMessageParams(
      {required this.isGroup,
      required this.group,
      required this.personal,
      required this.type,
      required this.discussionId});
}
