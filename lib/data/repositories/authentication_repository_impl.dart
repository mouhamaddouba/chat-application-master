import 'dart:async';
import 'dart:io';
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/data_sources/local_data_sources/authentication_local_data_source.dart';
import 'package:chat_application/data/data_sources/remote_data_sources/authentication_remote_data_source.dart';
import 'package:chat_application/data/tables/user_table.dart';
import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/domain/repositories/authentication_repository.dart';
import 'package:dartz/dartz.dart';

class AuthenticationRepositoryImpl extends AuthenticationRepository {
  AuthenticationRemoteDataSource authenticationRemoteDataSource;
  AuthenticationLocalDataSource authenticationLocalDataSource;

  AuthenticationRepositoryImpl(
      {required this.authenticationRemoteDataSource,
      required this.authenticationLocalDataSource});

  @override
  Future<Either<AppError, UserEntity>> loginUser(
      {required String email, required String password}) async {
    try {
      final userData = await authenticationRemoteDataSource.login(
          email: email, password: password);
      await authenticationLocalDataSource.saveUserData(
          user: UserTable.fromMovieEntity(userData));
      await authenticationLocalDataSource.saveUserToken(
          token: userData.token ?? '');
      return Right(userData);
    } on UnauthorisedException {
      return const Left(AppError(errorType: ErrorType.api));
    } on SocketException {
      return const Left(AppError(errorType: ErrorType.network));
    } on SaveUserDataException {
      return const Left(AppError(errorType: ErrorType.database));
    } on SaveTokenException {
      return const Left(AppError(errorType: ErrorType.database));
    } on EmailOrPasswordException {
      return const Left(AppError(errorType: ErrorType.loginError));
    } on Exception {
      return const Left(AppError(errorType: ErrorType.network));
    }
  }

  @override
  Future<Either<AppError, bool>> logoutUser() async {
    try {
      await authenticationLocalDataSource.deleteUserData();
      await authenticationLocalDataSource.deleteUserToken();
      return const Right(true);
    } on DeleteTokenException {
      return const Left(AppError(errorType: ErrorType.database));
    } on DeleteUserDataException {
      return const Left(AppError(errorType: ErrorType.database));
    }
  }

  @override
  Future<Either<AppError, String?>> getToken() async {
    try {
      final token = await authenticationLocalDataSource.getUserToken();
      return Right(token);
    } on GetTokenException {
      return const Left(AppError(errorType: ErrorType.database));
    }
  }

  @override
  Future<Either<AppError, UserEntity?>> getUserData() async {
    try {
      final user = await authenticationLocalDataSource.getUserData();
      return Right(user);
    } on GetUserDataException {
      return const Left(AppError(errorType: ErrorType.database));
    }
  }
}
