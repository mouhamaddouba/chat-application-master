// ignore_for_file: overridden_fields
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:hive/hive.dart';

part 'user_table.g.dart';

@HiveType(typeId: 0)
class UserTable extends UserEntity {
  @override
  @HiveField(0)
  final String? id;
  @override
  @HiveField(1)
  final String? name;
  @override
  @HiveField(2)
  final String? image;

  UserTable({this.id, this.name, this.image})
      : super(id: id, name: name, image: image);

  factory UserTable.fromMovieEntity(UserEntity userEntity) {
    return UserTable(
        id: userEntity.id, name: userEntity.name, image: userEntity.image);
  }
}
