import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

import '../entities/app_error.dart';
import '../entities/no_params.dart';
import '../repositories/chat_repository.dart';

class FetchMembersFromLocal extends UseCase<void, NoParams> {
  final ChatRepository chatRepository;

  FetchMembersFromLocal(this.chatRepository);

  @override
  Future<Either<AppError, List<PersonalEntity>>> call(params) async {
    return await chatRepository.fetchMembers( );
  }
}