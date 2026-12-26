import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/domain/repositories/authentication_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class GetUserData extends UseCase<void, NoParams> {
  final AuthenticationRepository authenticationRepository;

  GetUserData(this.authenticationRepository);

  @override
  Future<Either<AppError, UserEntity?>> call(params) async {
    return await authenticationRepository.getUserData();
  }
}
