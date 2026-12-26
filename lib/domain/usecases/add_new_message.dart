import 'package:chat_application/domain/entities/add_new_message_params.dart';
import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

class AddNewMessage extends UseCase<void, AddNewMessageParams> {
  final SocketRepository socketRepository;

  AddNewMessage(this.socketRepository);

  @override
  Future<Either<AppError, bool>> call(params) async {
    return socketRepository.addNewMessage(
        isGroup: params.isGroup,
        content: params.content,
        personal: params.personal,
        group: params.group,
        file: params.file);
  }
}
