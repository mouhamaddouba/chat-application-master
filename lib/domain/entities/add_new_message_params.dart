import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'group_entitiy.dart';

class AddNewMessageParams {
  final bool isGroup;
  final GroupEntity group;
  final PersonalEntity personal;
  final String content;
  final FileEntity? file;

  AddNewMessageParams(
      {required this.isGroup,
      required this.group,
      required this.personal,
      this.file,
      required this.content});
}
