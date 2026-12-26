// ignore_for_file: overridden_fields
import 'package:chat_application/data/tables/message/message_table.dart';
import 'package:chat_application/data/tables/user_info/user_info_table.dart';
import 'package:hive/hive.dart';
import '../../../domain/entities/personal_entity.dart';
part 'personal_table.g.dart';

@HiveType(typeId: 3)
class PersonalTable extends PersonalEntity {
  @override
  @HiveField(0)
  final String? sId;

  //String? type;
  //String? description;
  @override
  @HiveField(1)
  final String? name;

  @override
  @HiveField(2)
  final String? logo;

  @HiveField(3)
  final UserInfoTable? userInfoTable;

  @override
  @HiveField(4)
  final int? newNotifications;

  @override
  @HiveField(5)
  List<String> membersIds;
  // String? createdDate;

  @HiveField(6)
  final List<MessagesTable>? messageTableList;

  PersonalTable(
      {this.sId,
      this.name,
      this.logo,
      this.membersIds = const [],
      this.userInfoTable,
      this.newNotifications,
      this.messageTableList})
      : super(
            userDataEntity: userInfoTable, messageList: messageTableList ?? []);

  factory PersonalTable.fromPersonalEntity(PersonalEntity personalEntity) {
    final messageTableList = personalEntity.messageList
        .map((e) => MessagesTable.fromMessageEntity(e))
        .toList();
    return PersonalTable(
      sId: personalEntity.sId,
      name: personalEntity.name,
      logo: personalEntity.logo,
      userInfoTable:
          UserInfoTable.fromUserInfoEntity(personalEntity.userDataEntity),
      messageTableList: messageTableList,
      membersIds: personalEntity.membersIds,
      newNotifications: personalEntity.newNotifications,
    );
  }
}
