import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/repositories/chat_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class SavePersonalChat extends UseCase<void, PersonalEntity> {
  final ChatRepository chatRepository;

  SavePersonalChat(this.chatRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return await chatRepository.savePersonalChat(personal: params);
  }
}
