// ignore_for_file: overridden_fields
import 'package:hive/hive.dart';

import '../../../domain/entities/user_info_entity.dart';

part 'user_info_table.g.dart';

@HiveType(typeId: 2)
class UserInfoTable extends UserInfoEntity {
  @override
  @HiveField(0)
  String? sId;

  @override
  @HiveField(1)
  String? name;

  @override
  @HiveField(2)
  bool? status;

  @override
  @HiveField(3)
  bool? workingStatus;

  @override
  @HiveField(4)
  String? lastSeen;

  UserInfoTable(
      {this.sId, this.name, this.lastSeen, this.status, this.workingStatus})
      : super();

  factory UserInfoTable.fromUserInfoEntity(UserInfoEntity? userInfoEntity) {
    return UserInfoTable(
        sId: userInfoEntity == null ? '' : userInfoEntity.sId,
        name: userInfoEntity == null ? '' : userInfoEntity.name,
        status: userInfoEntity == null ? false : userInfoEntity.status,
        workingStatus:
            userInfoEntity == null ? false : userInfoEntity.workingStatus,
        lastSeen: userInfoEntity == null ? '' : userInfoEntity.lastSeen);
  }
}
