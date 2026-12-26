import 'dart:io';
import 'package:chat_application/data/core/network_info.dart';
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/data_sources/local_data_sources/authentication_local_data_source.dart';
import 'package:chat_application/data/data_sources/local_data_sources/group_chat_local_data_source.dart';
import 'package:chat_application/data/data_sources/local_data_sources/message_local_data_source.dart';
import 'package:chat_application/data/data_sources/local_data_sources/personal_chat_local_data_source.dart';
import 'package:chat_application/data/data_sources/remote_data_sources/chat_remote_data_source.dart';
import 'package:chat_application/data/data_sources/remote_data_sources/socket_data_source.dart';
import 'package:chat_application/data/models/chat_model.dart';
import 'package:chat_application/data/models/group_model.dart';
import 'package:chat_application/data/models/personal_model.dart';
import 'package:chat_application/data/tables/groups/group_table.dart';
import 'package:chat_application/data/tables/message/message_table.dart';
import 'package:chat_application/data/tables/personal/personal_table.dart';
import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/chat_entity.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/repositories/chat_repository.dart';
import 'package:chat_application/main.dart';
import 'package:dartz/dartz.dart';

class ChatRepositoryImpl extends ChatRepository {
  final ChatRemoteDataSource chatRemoteDataSource;
  final GroupChatLocalDataSource groupChatLocalDataSource;
  final PersonalChatLocalDataSource personalLocalDataSource;
  final AuthenticationLocalDataSource authenticationLocalDataSource;
  final MessagesLocalDataSource messagesLocalDataSource;
  final SocketDataSource chatSocketDataSource;
  NetworkInfo networkInfo;

  ChatRepositoryImpl(
      {required this.messagesLocalDataSource,
      required this.chatRemoteDataSource,
      required this.groupChatLocalDataSource,
      required this.personalLocalDataSource,
      required this.authenticationLocalDataSource,
      required this.chatSocketDataSource,
      required this.networkInfo});

  @override
  Future<Either<AppError, ChatEntity>> fetchUserChat() async {
    try {
      final localData = await groupChatLocalDataSource.getGroupCount() +
          await personalLocalDataSource.getPersonalCount();
      // && localData == 0
      if (await networkInfo.isConnected) {
        final token = await authenticationLocalDataSource.getUserToken();
        final chats = await chatRemoteDataSource.fetchChats(token: token ?? '');

        List<GroupTable> groups =
            chats.groups.map((e) => GroupTable.fromGroupEntity(e)).toList();
        List<PersonalTable> personals = chats.personals
            .map((e) => PersonalTable.fromPersonalEntity(e))
            .toList();
        await groupChatLocalDataSource.saveAllGroupsData(groups: groups);
        await personalLocalDataSource.saveAllPersonalChats(
            personalChats: personals);
        return Right(chats);
      } else {
        final localChats = ChatModel();

        final localGroups = await groupChatLocalDataSource.getAllGroupsData();
        localGroups.sort((a, b) =>
            (b.newNotifications) ?? 0.compareTo((a.newNotifications) ?? 0));

        final localPersonals =
            await personalLocalDataSource.getAllPersonalChats();
        localPersonals.sort((a, b) =>
            (b.newNotifications) ?? 0.compareTo((a.newNotifications) ?? 0));
        localChats.groups =
            localGroups.map((e) => GroupModel.fromEntity(e)).toList();
        localChats.personals =
            localPersonals.map((e) => PersonalModel.fromEntity(e)).toList();

        return Right(localChats);
      }
    } on GetAllGroupsDataException {
      return const Left(AppError(errorType: ErrorType.database));
    } on GetAllPersonalChatsException {
      return const Left(AppError(errorType: ErrorType.database));
    } on SaveAllGroupsDataException {
      return const Left(AppError(errorType: ErrorType.database));
    } on SaveAllPersonalChatsException {
      return const Left(AppError(errorType: ErrorType.database));
    } on GetGroupsCountException {
      return const Left(AppError(errorType: ErrorType.database));
    } on GetPersonalCountException {
      return const Left(AppError(errorType: ErrorType.database));
    } on UnauthorisedException {
      return const Left(AppError(errorType: ErrorType.api));
    } on SocketException {
      return const Left(AppError(errorType: ErrorType.network));
    } on Exception {
      return const Left(AppError(errorType: ErrorType.network));
    }
  }

  @override
  Future<Either<AppError, List<MessagesEntity>>> fetchOldMessage({
    required String chatId,
    required int offset,
    required int limit,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        final token = await authenticationLocalDataSource.getUserToken();
        final messages = await chatRemoteDataSource.fetchOldMessages(
            token: token ?? '', limit: limit, chatId: chatId, offset: offset);
        List<MessagesTable> messageList =
            messages.map((e) => MessagesTable.fromMessageEntity(e)).toList();
        await messagesLocalDataSource.saveAllMessageChat(messages: messageList);
        return Right(messages);
      } else {
        List<MessagesEntity> messageEntity;
        List<MessagesTable?> localDataMessages = await messagesLocalDataSource
            .getMessagesForSpecificChat(chatId: chatId);

        messageEntity = localDataMessages.cast<MessagesEntity>();
        return Right(messageEntity);
      }
    } on GetAllMessagesChatException {
      return const Left(AppError(errorType: ErrorType.database));
    } on SaveAllMessagesChatException {
      return const Left(AppError(errorType: ErrorType.database));
    } on GetMessagesCountException {
      return const Left(AppError(errorType: ErrorType.database));
    } on UnauthorisedException {
      return const Left(AppError(errorType: ErrorType.api));
    } on SocketException {
      return const Left(AppError(errorType: ErrorType.network));
    } on Exception {
      return const Left(AppError(errorType: ErrorType.network));
    }
  }

  @override
  Future<Either<AppError, bool>> saveOneMessage(
      {required MessagesEntity message}) async {
    try {
      final isSaved = await messagesLocalDataSource.saveMessageChat(
          message: MessagesTable.fromMessageEntity(message));
      return Right(isSaved);
    } on SaveMessageChatException {
      return const Left(AppError(errorType: ErrorType.database));
    }
  }

  @override
  Future<Either<AppError, bool>> updateMessage({
    required MessagesEntity message,
  }) async {
    try {
      final done = await messagesLocalDataSource.saveMessageChat(
          message: MessagesTable.fromMessageEntity(message));
      return right(done);
    } on SaveNewEditDiscussionException {
      return const Left(AppError(errorType: ErrorType.database));
    }
  }

  @override
  Future<Either<AppError, List<PersonalEntity>>> fetchMembers() async {
    try {
      List<PersonalEntity> personalsEntity;
      final members = await personalLocalDataSource.getAllPersonalChats();
      personalsEntity = members.cast<PersonalEntity>();
      return Right(personalsEntity);
    } on GetAllPersonalChatsException {
      return const Left(AppError(errorType: ErrorType.database));
    } on Exception {
      return const Left(AppError(errorType: ErrorType.network));
    }
  }

  @override
  Future<Either<AppError, List<MessagesEntity>>> fetchArchivedMessages({
    required String chatId,
    required int offset,
    required int limit,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        final token = await authenticationLocalDataSource.getUserToken();
        final archivedMessages =
            await chatRemoteDataSource.fetchArchivedMessages(
                token: token ?? '',
                limit: limit,
                chatId: chatId,
                offset: offset);
        List<MessagesTable> messageList = archivedMessages
            .map((e) => MessagesTable.fromMessageEntity(e))
            .toList();
        await messagesLocalDataSource.saveAllMessageChat(messages: messageList);
        return Right(archivedMessages);
      } else {
        List<MessagesEntity> messageEntity;
        List<MessagesTable?> localDataMessages = await messagesLocalDataSource
            .getMessagesForSpecificChat(chatId: chatId, status: 'archive');
        messageEntity = localDataMessages.cast<MessagesEntity>();
        return Right(messageEntity);
      }
    } on GetMessagesForSpecificChatException {
      return const Left(AppError(errorType: ErrorType.database));
    } on SaveAllMessagesChatException {
      return const Left(AppError(errorType: ErrorType.database));
    } on UnauthorisedException {
      return const Left(AppError(errorType: ErrorType.api));
    } on SocketException {
      return const Left(AppError(errorType: ErrorType.network));
    } on Exception {
      return const Left(AppError(errorType: ErrorType.network));
    }
  }

  @override
  Future<Either<AppError, GroupEntity>> createGroup({
    required String groupName,
    required String descriptionName,
    required List<String> membersIds,
    required String groupLogo,
  }) async {
    try {
      final token = await authenticationLocalDataSource.getUserToken();
      final group = await chatRemoteDataSource.createNewGroup(
        token: token ?? '',
        groupName: groupName,
        descriptionName: descriptionName,
        membersIds: membersIds,
        groupLogo: groupLogo,
      );
      return right(group);
    } on UnauthorisedException {
      return const Left(AppError(errorType: ErrorType.api));
    } on SocketException {
      return const Left(AppError(errorType: ErrorType.network));
    } on Exception {
      return const Left(AppError(errorType: ErrorType.network));
    }
  }

  @override
  Future<Either<AppError, FileEntity>> uploadAttachment(
      {required String filePath,
      required String fileName,
      required String tmpName}) async {
    try {
      final token = await authenticationLocalDataSource.getUserToken();
      final file = await chatRemoteDataSource.uploadFile(
        token: token ?? '',
        filePath: filePath,
        fileName: fileName,
        tmpName: tmpName,
      );
      logger.w(file.name);
      return right(file);
    } on UnauthorisedException {
      return const Left(AppError(errorType: ErrorType.api));
    } on SocketException {
      return const Left(AppError(errorType: ErrorType.network));
    } on Exception {
      return const Left(AppError(errorType: ErrorType.network));
    }
  }

  @override
  Future<Either<AppError, bool>> saveGroupChat(
      {required GroupEntity group}) async {
    try {
      await groupChatLocalDataSource.saveGroupData(
          group: GroupTable.fromGroupEntity(group));
      return const Right(true);
    } on SaveGroupDataException {
      return const Left(AppError(errorType: ErrorType.database));
    }
  }

  @override
  Future<Either<AppError, bool>> savePersonalChat(
      {required PersonalEntity personal}) async {
    try {
      await personalLocalDataSource.savePersonalChat(
          personalChat: PersonalTable.fromPersonalEntity(personal));
      return const Right(true);
    } on SaveGroupDataException {
      return const Left(AppError(errorType: ErrorType.database));
    }
  }
}
