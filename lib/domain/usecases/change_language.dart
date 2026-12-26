import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/repositories/app_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class ChangeLanguage extends UseCase<void, String> {
  final AppRepository appRepository;

  ChangeLanguage(this.appRepository);

  @override
  Future<Either<AppError, void>> call(params) async {
    return await appRepository.changeLanguage(language: params);
  }
}
