// ignore_for_file: overridden_fields
import 'package:chat_application/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  String? sId;
  String? token;
  NameDetails? nameDetails;
  String? email;
  String? password;
  int? employeeNumber;
  List<Role>? role;
  String? isDelete;
  bool? isActive;
  String? creationDate;
  bool? onlineStatus;
  bool? workingStatus;
  @override
  String? image;

  UserModel(
      {this.sId,
      this.nameDetails,
      this.email,
      this.password,
      this.employeeNumber,
      this.role,
      this.isDelete,
      this.isActive,
      this.creationDate,
      this.onlineStatus,
      this.workingStatus,
      this.token,
      this.image})
      : super(
          id: sId,
          name: "${nameDetails?.familyNameKanji} ${nameDetails?.nameKanji}",
        );

  factory UserModel.fromJson(Map<String, dynamic> json, accessToken) {
    final role = <Role>[];
    if (json['role'] != null) {
      json['role'].forEach((v) {
        role.add(Role.fromJson(v));
      });
    }
    return UserModel(
      token: accessToken,
      sId: json['_id'],
      isDelete: json['isDelete'],
      isActive: json['isActive'],
      creationDate: json['creationDate'],
      onlineStatus: json['onlineStatus'],
      workingStatus: json['workingStatus'],
      image: json['image'],
      email: json['email'],
      password: json['password'],
      employeeNumber: json['employeeNumber'],
      nameDetails: json['nameDetails'] != null
          ? NameDetails.fromJson(json['nameDetails'])
          : null,
      role: role,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    if (nameDetails != null) {
      data['nameDetails'] = nameDetails!.toJson();
    }
    data['email'] = email;
    data['password'] = password;
    data['employeeNumber'] = employeeNumber;
    if (role != null) {
      data['role'] = role!.map((v) => v.toJson()).toList();
    }
    data['isDelete'] = isDelete;
    data['isActive'] = isActive;
    data['creationDate'] = creationDate;
    data['onlineStatus'] = onlineStatus;
    data['workingStatus'] = workingStatus;
    data['image'] = image;
    return data;
  }
}

class NameDetails {
  String? nameKanji;
  String? familyNameKanji;
  String? nameKatakana;
  String? familyNameKatakana;

  NameDetails(
      {this.nameKanji,
      this.familyNameKanji,
      this.nameKatakana,
      this.familyNameKatakana});

  NameDetails.fromJson(Map<String, dynamic> json) {
    nameKanji = json['nameKanji'];
    familyNameKanji = json['familyNameKanji'];
    nameKatakana = json['nameKatakana'];
    familyNameKatakana = json['familyNameKatakana'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['nameKanji'] = nameKanji;
    data['familyNameKanji'] = familyNameKanji;
    data['nameKatakana'] = nameKatakana;
    data['familyNameKatakana'] = familyNameKatakana;
    return data;
  }
}

class Role {
  String? nameEn;
  String? name;

  Role({this.nameEn, this.name});

  Role.fromJson(Map<String, dynamic> json) {
    nameEn = json['nameEn'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['nameEn'] = nameEn;
    data['name'] = name;
    return data;
  }
}
