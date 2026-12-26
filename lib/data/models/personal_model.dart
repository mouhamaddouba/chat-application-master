// ignore_for_file: overridden_fields
import 'package:chat_application/data/models/user_info_model.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'message_model.dart';

class PersonalModel extends PersonalEntity {
  @override
  String? sId;
  @override
  String? type;
  @override
  String? name;
  @override
  String? description;
  @override
  List<String> membersIds;
  @override
  String? logo;
  @override
  String? createdDate;
  UserInfoModel? userData;
  @override
  int? newNotifications;
  List<MessageModel>? messages;

  PersonalModel(
      {this.sId,
      this.type,
      this.name,
      this.description,
      this.membersIds = const [],
      this.logo,
      this.createdDate,
      this.userData,
      this.newNotifications,
      this.messages})
      : super(messageList: messages ?? [], userDataEntity: userData);

  factory PersonalModel.fromJson(Map<String, dynamic> json) {
    final messages = <MessageModel>[];
    if (json['messages'] != null) {
      json['messages'].forEach((v) {
        messages.add(MessageModel.fromJson(v));
      });
    }

    final members = <String>[];
    if (json['membersIds'] != null) {
      json['membersIds'].forEach((v) {
        members.add(v);
      });
    }

    return PersonalModel(
      sId: json['_id'],
      type: json['type'],
      name: json['name'],
      description: json['description'],
      membersIds: members,
      logo: json['logo'],
      createdDate: json['createdDate'],
      userData: json['userData'] != null
          ? UserInfoModel.fromJson(json['userData'])
          : null,
      newNotifications: json['newNotifications'],
      messages: messages,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['type'] = type;
    data['name'] = name;
    data['description'] = description;
    data['membersIds'] = membersIds;
    data['logo'] = logo;
    data['createdDate'] = createdDate;
    if (userData != null) {
      data['userData'] = userData!.toJson();
    }
    data['newNotifications'] = newNotifications;
    if (messages != null) {
      data['messages'] = messages!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  factory PersonalModel.fromEntity(PersonalEntity entity) {
    final messages =
        entity.messageList.map((e) => MessageModel.fromEntity(e)).toList();
    return PersonalModel(
        sId: entity.sId,
        name: entity.name,
        createdDate: entity.createdDate,
        messages: messages,
        newNotifications: entity.newNotifications,
        membersIds: entity.membersIds,
        logo: entity.logo,
        type: entity.type,
        description: entity.description,
        userData: UserInfoModel.fromEntity(entity.userDataEntity));
  }

  /// The chat object the socket server expects next to every event.
  static Map<String, dynamic> toChatMap(PersonalModel p) => {
        '_id': p.sId,
        'type': 'personal',
        'name': p.name,
        'description': '',
        'membersIds': p.membersIds,
        'logo': p.logo,
        'createdDate': p.createdDate,
        'userData': {
          '_id': p.userData?.sId,
          'name': p.userData?.name,
          'status': p.userData?.status ?? false,
          'workingStatus': p.userData?.workingStatus ?? false,
          'lastSeen': p.userData?.lastSeen,
        },
        'newNotifications': 0,
        'messages': const [],
      };
}
