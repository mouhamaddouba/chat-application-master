import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/like_message_params.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class LikeMessage extends UseCase<void, LikeMessageParams> {
  final SocketRepository socketRepository;

  LikeMessage(this.socketRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return socketRepository.likeMessage(
        group: params.group,
        personal: params.personal,
        isGroup: params.isGroup,
        type: params.type,
        discussionId: params.discussionId);
  }
}
