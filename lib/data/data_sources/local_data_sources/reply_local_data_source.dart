// ignore_for_file: prefer_typing_uninitialized_variables

import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/tables/replay/replay_table.dart';
import 'package:hive/hive.dart';

import '../../../main.dart';

abstract class ReplyLocalDataSource {
  Future<bool> saveReplyChat({required ReplyTable reply});
  Future<bool> deleteReplyChat({required String replyId});
  Future<ReplyTable?> getReplyChat({required String replyId});
  Future<bool> saveAllReplayChat({required List<ReplyTable> replies});
  Future<bool> deleteAllReplyChat();
  Future<List<ReplyTable?>> getAllReplyChat();
}

class ReplyLocalDataSourceImpl extends ReplyLocalDataSource {
  var replyBox;
  @override
  Future<bool> deleteAllReplyChat() async {
    try {
      replyBox = await Hive.openBox('replyBox');
      await replyBox.clear();
      logger.i('Delete All Replay Chats Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete All Replay Chats Failure from Local');
      throw deleteAllReplyChat();
    }
  }

  @override
  Future<bool> deleteReplyChat({required String replyId}) async {
    try {
      replyBox = await Hive.openBox('replyBox');
      await replyBox.delete(replyId);
      logger.i('Delete Reply Data Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete Reply Data Failure from Local');
      throw DeleteReplyChatException();
    }
  }

  @override
  Future<List<ReplyTable?>> getAllReplyChat() async {
    try {
      replyBox = await Hive.openBox('replyBox');
      if (replyBox.isNotEmpty) {
        final allReply = replyBox.values.toList().cast<ReplyTable>();
        logger.i('Get All Reply Chats Successfully from Local');
        return allReply;
      } else {
        logger.w('There is no Reply Chats in Local');
        return [];
      }
    } catch (e) {
      logger.e('Get All Reply Chats Failure from Local');
      throw GetAllReplyChatException();
    }
  }

  @override
  Future<ReplyTable?> getReplyChat({required String replyId}) async {
    try {
      replyBox = await Hive.openBox('replyBox');
      if (replyBox.isNotEmpty) {
        final reply = await replyBox.get(replyId);
        logger.i('Get Reply Data Successfully from Local');
        return reply;
      } else {
        logger.w('There is no Reply Data in Local');
        return null;
      }
    } catch (e) {
      logger.e('Get Reply Data Failure from Local');
      throw GetReplyChatException();
    }
  }

  @override
  Future<bool> saveAllReplayChat({required List<ReplyTable> replies}) async {
    try {
      replyBox = await Hive.openBox('replyBox');
      for (int i = 0; i < replies.length; i++) {
        replyBox.put(replies[i].sId, replies[i]);
      }
      logger.i('Save All Reply Chats Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save All Reply Chats Failure in Local');
      throw SaveAllReplyChatException();
    }
  }

  @override
  Future<bool> saveReplyChat({required ReplyTable reply}) async {
    try {
      replyBox = await Hive.openBox('replyBox');
      await replyBox.put(reply.sId, reply);
      logger.i('Save Reply Data Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save Reply Data Failure in Local');
      throw SaveReplyChatException();
    }
  }
}
