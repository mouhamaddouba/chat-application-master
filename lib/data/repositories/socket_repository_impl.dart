import 'dart:convert';

import 'package:chat_application/common/enums/event_enum.dart';
import 'package:chat_application/common/utilities/show_toast_message.dart';
import 'package:chat_application/data/core/network_info.dart';
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/data_sources/local_data_sources/authentication_local_data_source.dart';
import 'package:chat_application/data/data_sources/local_data_sources/group_chat_local_data_source.dart';
import 'package:chat_application/data/data_sources/local_data_sources/offline_events_local_data_source.dart';
import 'package:chat_application/data/data_sources/local_data_sources/personal_chat_local_data_source.dart';
import 'package:chat_application/data/data_sources/remote_data_sources/socket_data_source.dart';
import 'package:chat_application/data/models/file_model.dart';
import 'package:chat_application/data/models/group_model.dart';
import 'package:chat_application/data/models/message_model.dart';
import 'package:chat_application/data/models/personal_model.dart';
import 'package:chat_application/data/models/replay_model.dart';
import 'package:chat_application/data/models/sender_model.dart';
import 'package:chat_application/data/tables/offline-event_queue/offline-event_queue_table.dart';
import 'package:chat_application/domain/entities/app_error.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:dartz/dartz.dart';

/// Sends every chat event over the socket. Payloads are built as maps and
/// encoded with [jsonEncode] (the old version glued strings together, which
/// broke as soon as a message contained a quote or a new line). The shape of
/// each payload is unchanged, so the same server keeps working.
class SocketRepositoryImpl extends SocketRepository {
  SocketDataSource chatSocketDataSource;
  NetworkInfo networkInfo;
  OfflineEventsLocalDataSource offlineEventsLocalDataSource;
  AuthenticationLocalDataSource authenticationLocalDataSource;
  GroupChatLocalDataSource groupChatLocalDataSource;
  PersonalChatLocalDataSource personalChatLocalDataSource;

  SocketRepositoryImpl(
      {required this.networkInfo,
      required this.chatSocketDataSource,
      required this.groupChatLocalDataSource,
      required this.offlineEventsLocalDataSource,
      required this.personalChatLocalDataSource,
      required this.authenticationLocalDataSource});

  Map<String, dynamic> _chat(
          bool isGroup, GroupEntity? group, PersonalEntity? personal) =>
      isGroup
          ? GroupModel.toChatMap(GroupModel.fromEntity(group ?? GroupEntity()))
          : PersonalModel.toChatMap(
              PersonalModel.fromEntity(personal ?? PersonalEntity()));

  String _contentTypeFor(FileEntity? file) {
    if (file == null) return 'text';
    const images = {'png', 'jpg', 'jpeg', 'gif', 'webp', 'heic'};
    return images.contains((file.ext ?? '').toLowerCase()) ? 'image' : 'file';
  }

  /// Sends now when online, otherwise keeps the event for later.
  Future<void> _sendOrQueue({
    required EventEnum type,
    required Map<String, dynamic> payload,
    required void Function(String data) send,
    String? offlineToast,
  }) async {
    final data = jsonEncode(payload);
    if (await networkInfo.isConnected) {
      send(data);
    } else {
      final lastId = await offlineEventsLocalDataSource.getEventCount();
      if (offlineToast != null) showToastMessage(message: offlineToast);
      await offlineEventsLocalDataSource.storeEvent(
        event: OfflineEventsQueueTable(
            id: lastId, data: data, status: 'pending', type: type.name),
      );
    }
  }

  @override
  Either<AppError, bool> closeConnection() {
    try {
      chatSocketDataSource.closeConnection();
      return const Right(true);
    } on CloseConnectionSocketException {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> newConnection() async {
    try {
      final user = await authenticationLocalDataSource.getUserData();
      if (user?.id == null) return const Right(false);
      chatSocketDataSource.newConnection(
          id: user?.id ?? '', name: user?.name ?? '');
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> addNewMessage(
      {required bool isGroup,
      required GroupEntity group,
      required PersonalEntity personal,
      required String content,
      FileEntity? file}) async {
    try {
      final sender = await authenticationLocalDataSource.getUserData();
      final message = MessageModel(
        content: content,
        sender: SenderModel(
            sId: sender?.id,
            name: sender?.name?.split(' ').first,
            img: sender?.image),
        file: file == null ? null : FileModel.fromEntity(file),
        contentType: _contentTypeFor(file),
        status: 'open',
        likes: [],
        replies: [],
      );
      await _sendOrQueue(
        type: EventEnum.sendMessage,
        payload: {
          'chat': _chat(isGroup, group, personal),
          'newDiscussion': MessageModel.toSocketMap(message),
        },
        send: (data) => chatSocketDataSource.newDiscussion(data: data),
        offlineToast: 'offline_message_queued',
      );
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> changeMessageStatus({
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required String status,
    required String discussionId,
  }) async {
    try {
      final sender = await authenticationLocalDataSource.getUserData();
      await _sendOrQueue(
        type: EventEnum.changeMessageStatus,
        payload: {
          'chat': _chat(isGroup, group, personal),
          'status': status,
          'discussionId': discussionId,
          'userId': sender?.id,
          'userName': sender?.name,
          'userImg': sender?.image,
        },
        send: (data) => chatSocketDataSource.changeMessageStatus(data: data),
        offlineToast: 'offline_status_queued',
      );
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> editDiscussion(
      {required bool isGroup,
      required GroupEntity group,
      required PersonalEntity personal,
      required String discussionId,
      required String discussionContent}) async {
    try {
      await _sendOrQueue(
        type: EventEnum.editMessage,
        payload: {
          'chat': _chat(isGroup, group, personal),
          'discussion': {'_id': discussionId, 'content': discussionContent},
        },
        send: (data) => chatSocketDataSource.editDiscussion(data: data),
        offlineToast: 'offline_edit_queued',
      );
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> newReplay({
    required String discussionId,
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required String content,
    String? contentType,
    FileEntity? file,
  }) async {
    try {
      final sender = await authenticationLocalDataSource.getUserData();
      final reply = ReplayModel(
        sender: SenderModel(
            sId: sender?.id, name: sender?.name, img: sender?.image),
        content: content,
        contentType: _contentTypeFor(file),
        file: file != null ? FileModel.fromEntity(file) : null,
      );
      await _sendOrQueue(
        type: EventEnum.sendReplay,
        payload: {
          'chat': _chat(isGroup, group, personal),
          'discussionId': discussionId,
          'newReply': ReplayModel.toSocketMap(reply),
        },
        send: (data) => chatSocketDataSource.newReplay(data: data),
        offlineToast: 'offline_message_queued',
      );
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> removeNewNotifications(
      {required String chatId}) async {
    try {
      await _sendOrQueue(
        type: EventEnum.removeNewNotifications,
        payload: {'chatId': chatId},
        send: (data) =>
            chatSocketDataSource.removeNewNotifications(data: data),
      );
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> shareDiscussion({
    required MessagesEntity message,
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required FileEntity? file,
  }) async {
    try {
      final userData = await authenticationLocalDataSource.getUserData();
      final shared = MessageModel.fromEntity(message);
      await _sendOrQueue(
        type: EventEnum.shareMessage,
        payload: {
          'chat': _chat(isGroup, group, personal),
          'newDiscussion': MessageModel.toSocketMap(shared),
          'userId': userData?.id,
          'userName': userData?.name,
          'userImg': userData?.image,
        },
        send: (data) => chatSocketDataSource.shareDiscussion(data: data),
        offlineToast: 'offline_message_queued',
      );
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> updateGroupInfo(
      {required GroupEntity group,
      required List<String> oldAndNewMembers,
      required String? logo}) async {
    try {
      final user = await authenticationLocalDataSource.getUserData();
      final members = <String>{
        if (user?.id != null) user!.id!,
        ...oldAndNewMembers,
      }.toList();
      chatSocketDataSource.updateGroupInfo(
        data: jsonEncode({
          'chat': GroupModel.toChatMap(GroupModel.fromEntity(group)),
          'oldAndNewMembers': members,
          'logo': logo,
        }),
      );
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> likeMessage(
      {required bool isGroup,
      required GroupEntity group,
      required PersonalEntity personal,
      required String type,
      required String discussionId}) async {
    try {
      final user = await authenticationLocalDataSource.getUserData();
      await _sendOrQueue(
        type: EventEnum.likeMessage,
        payload: {
          'chat': _chat(isGroup, group, personal),
          'type': type,
          'discussionId': discussionId,
          'userId': user?.id,
          'userName': user?.name,
          'userImg': user?.image,
        },
        send: (data) => chatSocketDataSource.likeMessage(data: data),
        offlineToast: 'offline_like_queued',
      );
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> fetchOldEvents() async {
    try {
      chatSocketDataSource.fetchOldEvents();
      return const Right(true);
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }

  @override
  Future<Either<AppError, bool>> sendOfflineEvents() async {
    try {
      final events =
          await offlineEventsLocalDataSource.getAllOfflineEvents() ?? [];
      for (final event in events) {
        final data = '${event.data}';
        final type = event.type;
        if (type == EventEnum.sendMessage.name) {
          chatSocketDataSource.newDiscussion(data: data);
        } else if (type == EventEnum.changeMessageStatus.name) {
          chatSocketDataSource.changeMessageStatus(data: data);
        } else if (type == EventEnum.editMessage.name) {
          chatSocketDataSource.editDiscussion(data: data);
        } else if (type == EventEnum.sendReplay.name) {
          chatSocketDataSource.newReplay(data: data);
        } else if (type == EventEnum.removeNewNotifications.name) {
          chatSocketDataSource.removeNewNotifications(data: data);
        } else if (type == EventEnum.shareMessage.name) {
          chatSocketDataSource.shareDiscussion(data: data);
        } else if (type == EventEnum.likeMessage.name) {
          chatSocketDataSource.likeMessage(data: data);
        }
        await offlineEventsLocalDataSource.deleteEvent(id: event.id ?? -1);
      }
      return const Right(true);
    } on GetOfflineEventsCountException {
      return const Left(AppError(errorType: ErrorType.database));
    } on DeleteOfflineEventsException {
      return const Left(AppError(errorType: ErrorType.database));
    } catch (e) {
      return const Left(AppError(errorType: ErrorType.socket));
    }
  }
}
