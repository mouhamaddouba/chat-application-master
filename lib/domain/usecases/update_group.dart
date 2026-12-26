import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/update_group_params.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class UpdateGroup extends UseCase<void, UpdateGroupParams> {
  final SocketRepository socketRepository;

  UpdateGroup(this.socketRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return socketRepository.updateGroupInfo(
        group: params.group,
        logo: params.logo,
        oldAndNewMembers: params.oldAndNewMembers);
  }
}
