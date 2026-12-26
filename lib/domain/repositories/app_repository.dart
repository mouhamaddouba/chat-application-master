import 'package:chat_application/domain/entities/app_error.dart';
import 'package:dartz/dartz.dart';

abstract class AppRepository {
  Future<Either<AppError, void>> changeLanguage({required String language});
  Future<Either<AppError, String?>> getPreferredLanguage();
  Future<Either<AppError, void>> changeFontSize({required double size});
  Future<Either<AppError, double>> getPreferredFontSize();
}
