// ignore_for_file: overridden_fields
import 'package:hive/hive.dart';

import '../../../domain/entities/file_entity.dart';

part 'file_table.g.dart';

@HiveType(typeId: 7)
class FileTable extends FileEntity {
  @override
  @HiveField(0)
  final String? name;
  @override
  @HiveField(1)
  final String? size;
  @override
  @HiveField(2)
  final String? url;

  @override
  @HiveField(3)
  final String? ext;

  FileTable({this.name, this.size, this.url, this.ext}) : super();

  factory FileTable.fromFileEntity(FileEntity? fileEntity) {
    return FileTable(
        name: fileEntity?.name,
        url: fileEntity?.url,
        size: fileEntity?.size,
        ext: fileEntity?.ext);
  }
}
