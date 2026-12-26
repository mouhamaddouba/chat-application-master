// ignore_for_file: overridden_fields

import 'package:chat_application/domain/entities/user_info_entity.dart';

class UserInfoModel extends UserInfoEntity {
  @override
  String? sId;
  @override
  String? name;
  @override
  bool? status;
  @override
  bool? workingStatus;
  @override
  String? lastSeen;

  UserInfoModel(
      {this.sId, this.name, this.status, this.workingStatus, this.lastSeen});

  UserInfoModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    status = json['status'];
    workingStatus = json['workingStatus'];
    lastSeen = json['lastSeen'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['status'] = status;
    data['workingStatus'] = workingStatus;
    data['lastSeen'] = lastSeen;
    return data;
  }

  factory UserInfoModel.fromEntity(UserInfoEntity? entity) {
    return UserInfoModel(
      status: entity?.status,
      name: entity?.name,
      sId: entity?.sId,
      workingStatus: entity?.workingStatus,
      lastSeen: entity?.lastSeen,
    );
  }
}
