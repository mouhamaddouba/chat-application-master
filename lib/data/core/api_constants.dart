class ApiConstants {
  static const String baseUrl =
      'https://smagroup.gyoumu.cloud/server/web/index.php';

  ///Authentication Urls
  static const String loginUrl = '/users/login';

  ///Chats Urls
  static const String chatUrl = '/chat/api/get_user_chats';
  static const String oldMessages = '/chat/api/get_old_messages';

  ///ArchivedMessages Urls
  static const String archivedMessagesUrl = '/chat/api/get_archived_messages';

  ///Create Group Urls
  static const String createGroupUrl = '/chat/api/create_group';

  ///Upload File
  static const String uploadFileUrl = '/chat/api/upload_file';
}
