import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/file_param.dart';
import 'package:chat_application/domain/usecases/use_case.dart';
import 'package:dartz/dartz.dart';

import '../entities/app_error.dart';
import '../repositories/chat_repository.dart';

class UploadeFile extends UseCase<void, FileParam> {
  final ChatRepository chatRepository;

  UploadeFile(this.chatRepository);

  @override
  Future<Either<AppError, FileEntity>> call(params) async {
    return await chatRepository.uploadAttachment(
        filePath: params.url, fileName: params.name, tmpName: params.ext);
  }
}
