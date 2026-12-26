import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class SendOfflineEvents extends UseCase<void, NoParams> {
  final SocketRepository socketRepository;

  SendOfflineEvents(this.socketRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return socketRepository.sendOfflineEvents();
  }
}
