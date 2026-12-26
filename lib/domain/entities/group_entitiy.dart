import 'message_entity.dart';

class GroupEntity {
  String? sId;
  String? type;
  String? name;
  String? description;
  List<String> membersIds;
  String? logo;
  String? createdDate;
  int? newNotifications;
  List<MessagesEntity> messageList;

  GroupEntity(
      {this.sId,
      this.type,
      this.name,
      this.description,
      this.membersIds = const [],
      this.logo,
      this.createdDate,
      this.newNotifications,
      this.messageList = const []});
}
