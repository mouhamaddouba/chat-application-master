import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/repositories/chat_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class SaveOneMessage extends UseCase<void, MessagesEntity> {
  final ChatRepository chatRepository;

  SaveOneMessage(this.chatRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return await chatRepository.saveOneMessage(message: params);
  }
}
