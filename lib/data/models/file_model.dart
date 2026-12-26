// ignore_for_file: overridden_fields

import 'package:chat_application/domain/entities/file_entity.dart';

class FileModel extends FileEntity {
  @override
  String? name;
  @override
  String? url;
  @override
  String? size;
  @override
  String? ext;

  FileModel({this.name, this.url, this.size, this.ext});

  factory FileModel.fromJson(Map<String, dynamic> json) {
    return FileModel(
      name: json['name'],
      url: json['url'],
      size: json['size'] == null ? null : '${json['size']}',
      ext: json['ext'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['url'] = url;
    data['size'] = size;
    data['ext'] = ext;
    return data;
  }

  factory FileModel.fromEntity(FileEntity? entity) {
    return FileModel(
      name: entity?.name,
      ext: entity?.ext,
      size: entity?.size,
      url: entity?.url,
    );
  }
}
