import 'package:chat_application/domain/entities/personal_entity.dart';
import 'group_entitiy.dart';

class ChatEntity {
  List<GroupEntity> groups;
  List<PersonalEntity> personals;

  ChatEntity({this.groups = const [], this.personals = const []});
}
