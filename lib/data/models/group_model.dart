// ignore_for_file: overridden_fields

import 'package:chat_application/domain/entities/group_entitiy.dart';

import 'message_model.dart';

class GroupModel extends GroupEntity {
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
  @override
  int? newNotifications;
  List<MessageModel>? messages;

  GroupModel(
      {this.sId,
      this.type,
      this.name,
      this.description,
      this.membersIds = const [],
      this.logo,
      this.createdDate,
      this.newNotifications,
      this.messages})
      : super(messageList: messages ?? []);

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    final messages = <MessageModel>[];
    if (json['messages'] != null) {
      json['messages'].forEach((v) {
        messages.add(MessageModel.fromJson(v));
      });
    }
    return GroupModel(
        sId: json['_id'],
        type: json['type'],
        name: json['name'],
        description: json['description'],
        membersIds: json['membersIds'].cast<String>(),
        logo: json['logo'],
        createdDate: json['createdDate'],
        newNotifications: json['newNotifications'],
        messages: messages);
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
    data['newNotifications'] = newNotifications;
    if (messages != null) {
      data['messages'] = messages!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  factory GroupModel.fromEntity(GroupEntity entity) {
    final messages =
        entity.messageList.map((e) => MessageModel.fromEntity(e)).toList();
    return GroupModel(
      sId: entity.sId,
      name: entity.name,
      createdDate: entity.createdDate,
      messages: messages,
      newNotifications: entity.newNotifications,
      membersIds: entity.membersIds,
      logo: entity.logo,
      type: entity.type,
      description: entity.description,
    );
  }

  /// The chat object the socket server expects next to every event.
  static Map<String, dynamic> toChatMap(GroupModel group) => {
        '_id': group.sId,
        'type': 'group',
        'name': group.name,
        'description': group.description,
        'membersIds': group.membersIds,
        'logo': group.logo,
        'createdDate': group.createdDate,
        'newNotifications': 0,
        'messages': const [],
      };
}
