// ignore_for_file: overridden_fields

import 'package:chat_application/domain/entities/sender_entity.dart';

class SenderModel extends SenderEntity {
  @override
  String? sId;
  @override
  String? name;
  @override
  String? img;

  SenderModel({this.sId, this.name, this.img});

  factory SenderModel.fromJson(Map<String, dynamic> json) {
    return SenderModel(
      sId: json['_id'],
      name: json['name'],
      img: json['img'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['img'] = img;
    return data;
  }

  factory SenderModel.fromEntity(SenderEntity? entity) {
    return SenderModel(
      sId: entity?.sId,
      name: entity?.name,
      img: entity?.img,
    );
  }
}
