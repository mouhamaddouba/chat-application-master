import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/edit_discussion_params.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class EditDiscussion extends UseCase<void, EditDiscussionParams> {
  final SocketRepository socketRepository;

  EditDiscussion(this.socketRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return socketRepository.editDiscussion(
      group: params.group,
      isGroup: params.isGroup,
      personal: params.personal,
      discussionId: params.discussionId,
      discussionContent: params.discussionContent,
    );
  }
}
