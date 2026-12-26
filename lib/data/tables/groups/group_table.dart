// ignore_for_file: overridden_fields
import 'package:chat_application/data/tables/message/message_table.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:hive/hive.dart';

part 'group_table.g.dart';

@HiveType(typeId: 1)
class GroupTable extends GroupEntity {
  @override
  @HiveField(0)
  String? sId;
  // String? type;
  @override
  @HiveField(1)
  String? name;

  @override
  @HiveField(2)
  String? description;

  @override
  @HiveField(3)
  String? logo;

  @override
  @HiveField(4)
  int? newNotifications;

//String? createdDate;
  @override
  @HiveField(5)
  List<String> membersIds;

  @HiveField(6)
  List<MessagesTable>? messageTableList;

  GroupTable(
      {this.sId,
      this.name,
      this.description,
      this.logo,
      this.membersIds = const [],
      this.newNotifications,
      this.messageTableList})
      : super(
          messageList: messageTableList ?? [],
        );

  factory GroupTable.fromGroupEntity(GroupEntity groupEntity) {
    final messageTableList = groupEntity.messageList
        .map((e) => MessagesTable.fromMessageEntity(e))
        .toList();
    return GroupTable(
        sId: groupEntity.sId,
        name: groupEntity.name,
        description: groupEntity.description,
        logo: groupEntity.logo,
        newNotifications: groupEntity.newNotifications,
        messageTableList: messageTableList,
        membersIds: groupEntity.membersIds);
  }
}
