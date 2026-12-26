import 'package:chat_application/domain/entities/personal_entity.dart';

import 'group_entitiy.dart';

class EditDiscussionParams {
   final bool isGroup;
  final GroupEntity group;
  final PersonalEntity personal;
  final String discussionId;
  final String discussionContent;

  EditDiscussionParams(
      {required this.isGroup,
      required this.group,
      required this.personal, 
      required this.discussionId,
      required this.discussionContent});
}
