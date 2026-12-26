import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/share_discussion_params.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class ShareDiscussion extends UseCase<void, ShareDiscussionParams> {
  final SocketRepository socketRepository;

  ShareDiscussion(this.socketRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return socketRepository.shareDiscussion(
      isGroup: params.isGroup,
      group: params.group,
      personal: params.personal,
      message: params.messages,
      file: params.file,
    );
  }
}
