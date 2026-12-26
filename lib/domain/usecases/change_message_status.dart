import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/change_message_status_params.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class ChangeMessageStatus extends UseCase<void, ChangeMessageStatusParams> {
  final SocketRepository socketRepository;

  ChangeMessageStatus(this.socketRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return socketRepository.changeMessageStatus(
      isGroup: params.isGroup,
      personal: params.personal ?? PersonalEntity(),
      group: params.group ?? GroupEntity(),
      status: params.status,
      discussionId: params.discussionId,
    );
  }
}
