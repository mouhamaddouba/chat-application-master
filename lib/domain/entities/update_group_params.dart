import 'package:chat_application/domain/entities/group_entitiy.dart';

class UpdateGroupParams {
  final GroupEntity group;
  final List<String> oldAndNewMembers;
  final String? logo;

  UpdateGroupParams({
    required this.group,
    required this.oldAndNewMembers,
    this.logo,
  });
}
