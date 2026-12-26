import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/messages_params.dart';
import 'package:chat_application/domain/repositories/chat_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class FetchOldMessages extends UseCase<void, MessagesParams> {
  final ChatRepository chatRepository;

  FetchOldMessages(this.chatRepository);

  @override
  Future<Either<AppError, List<MessagesEntity>>> call(params) async {
    return await chatRepository.fetchOldMessage(
      chatId: params.chatId,
      offset: params.offset,
      limit: params.limit,
    );
  }
}
