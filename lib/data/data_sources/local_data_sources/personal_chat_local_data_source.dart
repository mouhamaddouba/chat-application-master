// ignore_for_file: prefer_typing_uninitialized_variables
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/tables/personal/personal_table.dart';
import 'package:hive/hive.dart';

import '../../../main.dart';

abstract class PersonalChatLocalDataSource {
  Future<bool> deletePersonalChat({required String personalId});
  Future<bool> deleteAllPersonalChats();
  Future<bool> savePersonalChat({required PersonalTable personalChat});
  Future<bool> saveAllPersonalChats(
      {required List<PersonalTable> personalChats});
  Future<PersonalTable?> getPersonalChat({required String personalId});
  Future<List<PersonalTable>> getAllPersonalChats();
  Future<int> getPersonalCount();
}

class PersonalChatLocalDataSourceImpl extends PersonalChatLocalDataSource {
  var personalBox;

  @override
  Future<bool> deletePersonalChat({required String personalId}) async {
    try {
      personalBox = await Hive.openBox('personalBox');
      await personalBox.delete(personalId);
      logger.i('Delete Personal Chats Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete Personal Chats Failure from Local');
      throw DeletePersonalChatException();
    }
  }

  @override
  Future<bool> deleteAllPersonalChats() async {
    try {
      personalBox = await Hive.openBox('personalBox');
      await personalBox.clear();
      logger.i('Delete All Personal Chats Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete All Personal Chats Failure from Local');
      throw DeleteAllPersonalChatsException();
    }
  }

  @override
  Future<bool> savePersonalChat({required PersonalTable personalChat}) async {
    try {
      personalBox = await Hive.openBox('personalBox');
      await personalBox.put(personalChat.sId, personalChat);
      logger.i('Save Personal Chats Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save Personal Chats Failure in Local');
      throw SavePersonalChatException();
    }
  }

  @override
  Future<bool> saveAllPersonalChats(
      {required List<PersonalTable> personalChats}) async {
    try {
      personalBox = await Hive.openBox('personalBox');
      for (int i = 0; i < personalChats.length; i++) {
        personalBox.put(personalChats[i].sId, personalChats[i]);
      }
      logger.i('Save All Personal Chats Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save All Personal Chats Failure in Local');
      throw SaveAllPersonalChatsException();
    }
  }

  @override
  Future<PersonalTable?> getPersonalChat({required String personalId}) async {
    try {
      personalBox = await Hive.openBox('personalBox');
      if (personalBox.isNotEmpty) {
        final personalChat = await personalBox.get(personalId);
        logger.i('Get Personal Chats Successfully from Local');
        return personalChat;
      } else {
        logger.w('There is no Personal Chats in Local');
        return null;
      }
    } catch (e) {
      logger.e('Get Personal Chats Failure from Local');
      throw GetPersonalChatException();
    }
  }

  @override
  Future<List<PersonalTable>> getAllPersonalChats() async {
    try {
      personalBox = await Hive.openBox('personalBox');
      if (personalBox.isNotEmpty) {
        List<PersonalTable> personalChats =
            personalBox.values.toList().cast<PersonalTable>();
        logger.i('Get All Personal Chats Successfully from Local');
        return personalChats;
      } else {
        logger.w('There is no Personal Chats in Local');
        return [];
      }
    } catch (e) {
      logger.e('Get All Personal Chats Failure from Local');
      throw GetAllPersonalChatsException();
    }
  }

  @override
  Future<int> getPersonalCount() async {
    personalBox = await Hive.openBox('personalBox');
    return personalBox.length;
  }
}
