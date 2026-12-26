import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/repositories/app_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class GetPreferredFontSize extends UseCase<double, NoParams> {
  final AppRepository appRepository;

  GetPreferredFontSize(this.appRepository);

  @override
  Future<Either<AppError, double>> call(NoParams params) async {
    return await appRepository.getPreferredFontSize();
  }
}
