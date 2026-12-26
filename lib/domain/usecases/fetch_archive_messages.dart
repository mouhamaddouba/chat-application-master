import 'package:chat_application/domain/entities/messages_params.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

import '../entities/app_error.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class FetchArchivedMessages extends UseCase<void, MessagesParams> {
  final ChatRepository chatRepository;

  FetchArchivedMessages(this.chatRepository);

  @override
  Future<Either<AppError, List<MessagesEntity>>> call(params) async {
    return await chatRepository.fetchArchivedMessages(
      chatId: params.chatId,
      offset: params.offset,
      limit: params.limit,
    );
  }
}
