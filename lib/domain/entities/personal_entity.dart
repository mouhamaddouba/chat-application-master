import 'package:chat_application/domain/entities/user_info_entity.dart';
import 'message_entity.dart';

class PersonalEntity {
  String? sId;
  String? type;
  String? name;
  String? description;
  List<String> membersIds;
  String? logo;
  String? createdDate;
  UserInfoEntity? userDataEntity;
  int? newNotifications;
  List<MessagesEntity> messageList;

  PersonalEntity(
      {this.sId,
      this.type,
      this.name,
      this.description,
      this.membersIds = const [],
      this.logo,
      this.createdDate,
      this.userDataEntity,
      this.newNotifications,
      this.messageList = const []});
}
