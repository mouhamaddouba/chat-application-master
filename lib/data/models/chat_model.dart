// ignore_for_file: overridden_fields
import 'package:chat_application/data/models/personal_model.dart';
import 'package:chat_application/domain/entities/chat_entity.dart';

import 'group_model.dart';

class ChatModel extends ChatEntity {
  String? status;
  List<GroupModel>? groupChats;
  List<PersonalModel>? personalChats;

  ChatModel({this.status, this.groupChats, this.personalChats})
      : super(groups: groupChats ?? [], personals: personalChats ?? []);

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    final groups = <GroupModel>[];
    final personals = <PersonalModel>[];
    if (json['groupChats'] != null) {
      json['groupChats'].forEach((v) {
        groups.add(GroupModel.fromJson(v));
      });
    }
    if (json['personalChats'] != null) {
      json['personalChats'].forEach((v) {
        personals.add(PersonalModel.fromJson(v));
      });
    }
    return ChatModel(
        status: json['status'], groupChats: groups, personalChats: personals);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (groupChats != null) {
      data['groupChats'] = groupChats!.map((v) => v.toJson()).toList();
    }
    if (personalChats != null) {
      data['personalChats'] = personalChats!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
