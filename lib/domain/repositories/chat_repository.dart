import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/chat_entity.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:dartz/dartz.dart';

abstract class ChatRepository {
  Future<Either<AppError, ChatEntity>> fetchUserChat();
  Future<Either<AppError, List<MessagesEntity>>> fetchOldMessage({
    required String chatId,
    required int offset,
    required int limit,
  });
  Future<Either<AppError, bool>> saveOneMessage(
      {required MessagesEntity message});

  Future<Either<AppError, bool>> updateMessage({
    required MessagesEntity message,
  });
  Future<Either<AppError, List<MessagesEntity>>> fetchArchivedMessages({
    required String chatId,
    required int offset,
    required int limit,
  });

  Future<Either<AppError, List<PersonalEntity>>> fetchMembers();

  Future<Either<AppError, GroupEntity>> createGroup({
    required String groupName,
    required String descriptionName,
    required List<String> membersIds,
    required String groupLogo,
  });

  Future<Either<AppError, FileEntity>> uploadAttachment({
    required String filePath,
    required String fileName,
    required String tmpName,
  });

  Future<Either<AppError, bool>> saveGroupChat({required GroupEntity group});

  Future<Either<AppError, bool>> savePersonalChat(
      {required PersonalEntity personal});
}
