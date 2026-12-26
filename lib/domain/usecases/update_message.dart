import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';
import '../entities/app_error.dart';
import '../repositories/chat_repository.dart';

class UpdateMessage extends UseCase<void, MessagesEntity> {
  final ChatRepository chatRepository;

  UpdateMessage(this.chatRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return await chatRepository.updateMessage(
      message: params,
    );
  }
}
