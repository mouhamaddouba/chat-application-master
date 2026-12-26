import 'package:chat_application/data/core/socket_client.dart';
import 'package:chat_application/data/core/socket_constant.dart';
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/models/group_model.dart';
import 'package:chat_application/main.dart';

abstract class SocketDataSource {
  void newConnection({required String id, required String name});

  void closeConnection();
  void fetchOldEvents();
  void newDiscussion({required String data});

  /// this method for like and dislike => type : "like" , type : "dislike"
  void likeMessage({required String data});

  /// the status parameters has three value :(close - open - archive)
  void changeMessageStatus({required String data});

  void newReplay({
    required String data,
  });

  void removeNewNotifications({required String data});

  void editDiscussion({required String data});

  void shareDiscussion({
    required String data,
  });

  void updateGroupInfo({required String data});
}

class SocketDataSourceImpl extends SocketDataSource {
  SocketClient socketClient;

  SocketDataSourceImpl({required this.socketClient});

  @override
  void closeConnection() {
    try {
      socketClient.closeConnection();
    } catch (e) {
      throw CloseConnectionSocketException();
    }
  }

  @override
  void newConnection({required String id, required String name}) {
    try {
      final data = '{"user": {"_id": "$id", "name": "$name"}}';
      socketClient.emit(event: SocketConstant.newConnection, data: data);
    } catch (e) {
      throw NewConnectionSocketException();
    }
  }

  @override
  void newDiscussion({required String data}) {
    try {
      socketClient.emit(event: SocketConstant.newDiscussion, data: data);
    } catch (e) {
      logger.e("NewMessageSocketException Error");
      throw NewMessageSocketException();
    }
  }

  @override
  void changeMessageStatus({required String data}) {
    try {
      socketClient.emit(event: SocketConstant.changeMessagesStatus, data: data);
    } catch (e) {
      throw ChangeMessageStatusSocketException();
    }
  }

  @override
  void editDiscussion({required String data}) {
    try {
      socketClient.emit(event: SocketConstant.editDiscussion, data: data);
    } catch (e) {
      throw ChangeMessageStatusSocketException();
    }
  }

  @override
  void likeMessage({required String data}) {
    try {
      socketClient.emit(event: SocketConstant.likeDiscussion, data: data);
    } catch (e) {
      throw LikeMessageSocketException();
    }
  }

  @override
  void newReplay({
    required String data,
  }) {
    try {
      socketClient.emit(event: SocketConstant.newReply, data: data);
    } catch (e) {
      throw NewReplaySocketException();
    }
  }

  @override
  void removeNewNotifications({required String data}) {
    try {
      socketClient.emit(
          event: SocketConstant.removeNewNotifications, data: data);
    } catch (e) {
      throw RemoveNewNotificationsSocketException();
    }
  }

  @override
  void shareDiscussion({
    required String data,
  }) {
    try {
      socketClient.emit(event: SocketConstant.shareDiscussion, data: data);
    } catch (e) {
      throw ShareDiscussionSocketException();
    }
  }

  @override
  void updateGroupInfo({required String data}) {
    try {
      socketClient.emit(event: SocketConstant.updateGroup, data: data);
    } catch (e) {
      throw UpdateGroupSocketException();
    }
  }

  @override
  void fetchOldEvents() {
    try {
      socketClient.emit(event: SocketConstant.getOfflineEvents, data: '{}');
    } catch (e) {
      throw GetOfflineSocketEventsException();
    }
  }
}
