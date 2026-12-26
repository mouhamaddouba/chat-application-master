import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/tables/sender/sender_table.dart';
import 'package:hive/hive.dart';

import '../../../main.dart';

abstract class SenderLocalDataSource {
  Future<bool> saveSenderChat({required SenderTable sender});
  Future<bool> deleteSenderChat({required String senderId});
  Future<SenderTable?> getSenderChat({required String senderId});
}

class SenderLocalDataSourceImpl extends SenderLocalDataSource {
  // ignore: prefer_typing_uninitialized_variables
  var senderBox;
  @override
  Future<bool> deleteSenderChat({required String senderId}) async {
    try {
      senderBox = await Hive.openBox('senderBox');
      await senderBox.delete(senderId);
      logger.i('Delete Sender Data Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete Sender Data Failure from Local');
      throw DeleteSenderChatException();
    }
  }

  @override
  Future<SenderTable?> getSenderChat({required String senderId}) async {
    try {
      senderBox = await Hive.openBox('senderBox');
      if (senderBox.isNotEmpty) {
        final sender = await senderBox.get(senderId);
        logger.i('Get Sender Data Successfully from Local');
        return sender;
      } else {
        logger.w('There is no Sender Data in Local');
        return null;
      }
    } catch (e) {
      logger.e('Get Sender Data Failure from Local');
      throw GetSenderChatException();
    }
  }

  @override
  Future<bool> saveSenderChat({required SenderTable sender}) async {
    try {
      senderBox = await Hive.openBox('senderBox');
      await senderBox.put(sender.sId, sender);
      logger.i('Save Sender Data Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save Sender Data Failure in Local');
      throw SaveSenderChatException();
    }
  }
}
