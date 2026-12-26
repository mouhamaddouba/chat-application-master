import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/repositories/chat_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class SaveGroupChat extends UseCase<void, GroupEntity> {
  final ChatRepository chatRepository;

  SaveGroupChat(this.chatRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return await chatRepository.saveGroupChat(group: params);
  }
}
