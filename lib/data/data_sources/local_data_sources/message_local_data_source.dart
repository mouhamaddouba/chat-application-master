// ignore_for_file: prefer_typing_uninitialized_variables

import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/tables/message/message_table.dart';
import 'package:hive/hive.dart';

import '../../../main.dart';

abstract class MessagesLocalDataSource {
  Future<bool> saveMessageChat({required MessagesTable message});
  Future<bool> deleteMessageChat({required String messageId});
  Future<MessagesTable?> getMessageChat({required String messageId});
  Future<bool> saveAllMessageChat({required List<MessagesTable> messages});
  Future<bool> deleteAllMessagesChat();
  Future<List<MessagesTable?>> getAllMessagesChat();
  Future<List<MessagesTable?>> getMessagesForSpecificChat(
      {required String chatId, String? status});
  Future<int> getMessagesCount();
}

class MessagesLocalDataSourceImpl extends MessagesLocalDataSource {
  var messageBox;
  //var allMessagesBox;
  @override
  Future<bool> deleteAllMessagesChat() async {
    try {
      messageBox = await Hive.openBox('messageBox');
      await messageBox.clear();
      logger.i('Delete All Messages Chats Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete All Messages Chats Failure from Local');
      throw DeleteAllReplyChatException();
    }
  }

  @override
  Future<bool> deleteMessageChat({required String messageId}) async {
    try {
      messageBox = await Hive.openBox('messageBox');
      await messageBox.delete(messageId);
      logger.i('Delete Message Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete Message Failure from Local');
      throw DeleteMessageChatException();
    }
  }

  @override
  Future<List<MessagesTable?>> getAllMessagesChat() async {
    try {
      messageBox = await Hive.openBox('messageBox');
      if (messageBox.isNotEmpty) {
        final allMessage = messageBox.values.toList().cast<MessagesTable>();
        logger.i('Get All Messages Chats Successfully from Local');
        return allMessage;
      } else {
        logger.w('There is no Message Chats in Local');
        return [];
      }
    } catch (e) {
      logger.e('Get All Messages Chats Failure from Local');
      throw GetAllMessagesChatException();
    }
  }

  @override
  Future<MessagesTable?> getMessageChat({required String messageId}) async {
    try {
      messageBox = await Hive.openBox('messageBox');
      if (messageBox.isNotEmpty) {
        final message = await messageBox.get(messageId);
        logger.i('Get Message Successfully from Local');
        return message;
      } else {
        logger.w('There is no Message in Local');
        return null;
      }
    } catch (e) {
      logger.e('Get Message Failure from Local');
      throw GetMessageChatException();
    }
  }

  @override
  Future<bool> saveAllMessageChat(
      {required List<MessagesTable> messages}) async {
    try {
      messageBox = await Hive.openBox('messageBox');
      for (int i = 0; i < messages.length; i++) {
        messageBox.put(messages[i].sId, messages[i]);
      }
      logger.i('Save All Messages Chats Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save All Messages Chats Failure in Local');
      throw SaveAllMessagesChatException();
    }
  }

  @override
  Future<bool> saveMessageChat({required MessagesTable message}) async {
    try {
      messageBox = await Hive.openBox('messageBox');
      await messageBox.put(message.sId, message);
      logger.i('Save Message Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save Message Failure in Local');
      throw SaveMessageChatException();
    }
  }

  @override
  Future<int> getMessagesCount() async {
    messageBox = await Hive.openBox('messageBox');
    return messageBox.length;
  }

  @override
  Future<List<MessagesTable?>> getMessagesForSpecificChat(
      {required String chatId, String? status}) async {
    List<MessagesTable> chatMessages = [];
    try {
      messageBox = await Hive.openBox('messageBox');

      List<MessagesTable> allMessage =
          messageBox.values.toList().cast<MessagesTable>();
      for (int i = 0; i < allMessage.length; i++) {
        if (status == null) {
          chatMessages.add(allMessage[i]);
        } else {
          if (allMessage[i].chatId == chatId &&
              allMessage[i].status == status) {
            chatMessages.add(allMessage[i]);
          }
        }
      }

      if (chatMessages.isNotEmpty) {
        logger.i('Get All Messages For This Chat Successfully from Local');
        return chatMessages.reversed.toList();
      } else {
        logger.w('There is no Messages For This Chats in Local');
        return [];
      }
    } catch (e) {
      logger.e('Get All Messages For Specific Chat Failure from Local');
      throw GetMessagesForSpecificChatException();
    }
  }
}
