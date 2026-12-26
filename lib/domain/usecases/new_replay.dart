import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/new_replay_params.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class NewReplay extends UseCase<void, NewReplayParams> {
  final SocketRepository socketRepository;

  NewReplay(this.socketRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return socketRepository.newReplay(
      discussionId: params.discussionId,
      isGroup: params.isGroup,
      group: params.group ?? GroupEntity(),
      personal: params.personal ?? PersonalEntity(),
      content: params.content,
      file: params.file,
    );
  }
}
