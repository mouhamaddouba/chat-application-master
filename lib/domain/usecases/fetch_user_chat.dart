import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/chat_entity.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/repositories/chat_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class FetchUserChat extends UseCase<void, NoParams> {
  final ChatRepository chatRepository;

  FetchUserChat(this.chatRepository);

  @override
  Future<Either<AppError, ChatEntity>> call(params) async {
    return await chatRepository.fetchUserChat();
  }
}
