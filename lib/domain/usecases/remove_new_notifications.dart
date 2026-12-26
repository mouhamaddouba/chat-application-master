import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class RemoveNewNotifications extends UseCase<void, String> {
  final SocketRepository socketRepository;

  RemoveNewNotifications(this.socketRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return socketRepository.removeNewNotifications(chatId: params);
  }
}
