import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:dartz/dartz.dart';

abstract class SocketRepository {
  Future<Either<AppError, bool>> newConnection();

  Future<Either<AppError, bool>> fetchOldEvents();

  Future<Either<AppError, bool>> addNewMessage(
      {required bool isGroup,
      required GroupEntity group,
      required PersonalEntity personal,
      required String content,
      FileEntity? file});

  Either<AppError, bool> closeConnection();

  /// this method for like and dislike => type : "like" , type : "dislike"
  Future<Either<AppError, bool>> likeMessage({
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required String type,
    required String discussionId,
  });

  /// the status parameters has three value :(close - open - archive)
  Future<Either<AppError, bool>> changeMessageStatus({
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required String status,
    required String discussionId,
  });

  Future<Either<AppError, bool>> newReplay({
    required String discussionId,
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required String content,
    String? contentType,
    FileEntity? file,
  });

  Future<Either<AppError, bool>> removeNewNotifications(
      {required String chatId});

  Future<Either<AppError, bool>> editDiscussion({
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required String discussionId,
    required String discussionContent,
  });

  Future<Either<AppError, bool>> shareDiscussion({
    required MessagesEntity message,
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required FileEntity? file,
  });

  Future<Either<AppError, bool>> updateGroupInfo({
    required GroupEntity group,
    required List<String> oldAndNewMembers,
    required String? logo,
  });

  Future<Either<AppError, bool>> sendOfflineEvents();
}
