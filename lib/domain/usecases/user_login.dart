import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/domain/entities/user_params.dart';
import 'package:chat_application/domain/repositories/authentication_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class UserLogin extends UseCase<void, UserParams> {
  final AuthenticationRepository authenticationRepositories;

  UserLogin(this.authenticationRepositories);

  @override
  Future<Either<AppError, UserEntity>> call(params) async {
    return await authenticationRepositories.loginUser(
        email: params.email, password: params.password);
  }
}
