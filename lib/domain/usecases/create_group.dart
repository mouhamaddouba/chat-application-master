import 'package:chat_application/domain/entities/create_group_params.dart';
import 'package:chat_application/domain/repositories/chat_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';
import '../entities/app_error.dart';
import '../entities/group_entitiy.dart';

class CreateGroup extends UseCase<void, CreateGroupParams> {
  final ChatRepository chatRepository;

  CreateGroup(this.chatRepository);

  @override
  Future<Either<AppError, GroupEntity>> call(params) async {
    return await chatRepository.createGroup(
        groupName: params.name,
        descriptionName: params.description,
        membersIds: params.members,
        groupLogo: params.logo);
  }
}
