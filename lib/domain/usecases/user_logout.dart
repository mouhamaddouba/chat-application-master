import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/repositories/authentication_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class UserLogout extends UseCase<void, NoParams> {
  final AuthenticationRepository authenticationRepositories;

  UserLogout(this.authenticationRepositories);

  @override
  Future<Either<AppError, void>> call(params) async {
    return await authenticationRepositories.logoutUser();
  }
}
