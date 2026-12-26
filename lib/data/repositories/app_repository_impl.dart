// ignore_for_file: prefer_const_constructors
import 'package:chat_application/data/data_sources/local_data_sources/app_repository_local_data_source.dart';
import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/repositories/app_repository.dart';
import 'package:dartz/dartz.dart';

class AppRepositoryImpl extends AppRepository {
  AppRepositoryLocalDataSource appRepositoryLocalDataSource;

  AppRepositoryImpl({required this.appRepositoryLocalDataSource});

  @override
  Future<Either<AppError, void>> changeFontSize({required double size}) async {
    try {
      final response = await appRepositoryLocalDataSource.changeFontSize(size);
// ignore: void_checks
      return Right(response);
    } on Exception {
      return Left(AppError(errorType: ErrorType.database));
    }
  }

  @override
  Future<Either<AppError, void>> changeLanguage(
      {required String language}) async {
    try {
      final response =
          await appRepositoryLocalDataSource.saveAppLanguage(language);
// ignore: void_checks
      return Right(response);
    } on Exception {
      return Left(AppError(errorType: ErrorType.database));
    }
  }

  @override
  Future<Either<AppError, double>> getPreferredFontSize() async {
    try {
      return Right(await appRepositoryLocalDataSource.getPreferredFontSize());
    } on Exception {
      return Left(AppError(errorType: ErrorType.database));
    }
  }

  @override
  Future<Either<AppError, String?>> getPreferredLanguage() async {
    try {
      return Right(
          await appRepositoryLocalDataSource.getAppLanguageFromLocal());
    } on Exception {
      return Left(AppError(errorType: ErrorType.database));
    }
  }
}
