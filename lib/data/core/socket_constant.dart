import 'app_config.dart';

class SocketConstant {
  SocketConstant._();

  static String get baseSocketUrl => AppConfig.socketUrl;

  ///Events
  static const String newConnection = 'newConnection';
  static const String newDiscussion = 'newDiscussion';
  static const String newReply = 'newReply';
  static const String likeReply = 'likeReply';
  static const String removeNewNotifications = 'removeNewNotifications';
  static const String likeDiscussion = 'likeDiscussion';
  static const String editDiscussion = 'editDiscussion';
  static const String changeMessagesStatus = 'changeMessageStatus';
  static const String shareDiscussion = 'shareDiscussion';
  static const String updateGroup = 'updateGroup';
  static const String getOfflineEvents = 'getOfflineEvents';
}
