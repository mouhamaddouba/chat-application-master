import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:dartz/dartz.dart';

abstract class AuthenticationRepository {
  Future<Either<AppError, UserEntity>> loginUser(
      {required String email, required String password});

  Future<Either<AppError, void>> logoutUser();

  Future<Either<AppError, String?>> getToken();
  Future<Either<AppError, UserEntity?>> getUserData();
}
