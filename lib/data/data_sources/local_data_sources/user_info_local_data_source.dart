
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/tables/user_info/user_info_table.dart';
import 'package:hive/hive.dart';

import '../../../main.dart';

abstract class UserInfoLocalDataSource {

  
   Future<bool> saveUserInfo({required UserInfoTable userInfo});
   Future<UserInfoTable?> getUserInfo({required String userInfoId});
   Future<bool>deleteUserInfo({required String userInfoId});
   Future<bool> updateUserInfo({required UserInfoTable userInfo,required String userInfoId});

}

class UserInfoLocalDataSourceImpl extends UserInfoLocalDataSource{
// ignore: prefer_typing_uninitialized_variables
var userInfoBox ;
 @override
  Future<bool> deleteUserInfo({required String userInfoId})async {
      try {
       userInfoBox = await Hive.openBox('userInfoBox');
      await userInfoBox.delete(userInfoId);
      logger.i('Delete User Data Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete User Data Failure from Local');
      throw DeleteUserInfoException();
    }
  }

 @override
  Future<bool> saveUserInfo({required UserInfoTable userInfo}) async{
    try {
    userInfoBox = await Hive.openBox('userInfoBox');
      await  userInfoBox .put(userInfo.sId, userInfo);
      logger.i('Save User Info Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save User Info Failure in Local');
      throw SaveUserInfoException();
    }
  }

  @override
  Future<UserInfoTable?> getUserInfo({required String userInfoId})async{
   try {
     userInfoBox = await Hive.openBox('userInfoBox');
      if (userInfoBox.isNotEmpty) {
        final userInfo = await userInfoBox.get(userInfoId);
        logger.i('Get User Info Successfully from Local');
        return userInfo;
      } else {
        logger.w('There is no User Info in Local');
        return null;
      }
    } catch (e) {
      logger.e('Get User Info Failure from Local');
      throw GetUserInfoException();
    }
  }

  @override
  Future<bool> updateUserInfo({required UserInfoTable userInfo,required String userInfoId}) async {
  
  try {
     userInfoBox = await Hive.openBox('userInfoBox');
      if (userInfoBox.isNotEmpty && userInfoBox.containsKey(userInfoId)) {
        userInfoBox.put(userInfoId,userInfo);
      
        logger.i(' Update User Info Successfully in local');
      }
      //  else {
      //   userInfoBox.clear();
      //   userInfoBox.put('userInfo', userInfo);
      //   logger.i(' Update User Info Successfully in local');
      // }
      return true;
    } catch (e) {
     logger.e('Update User Info Failure in local');
     throw UpdateUserInfoException();
    }

  
  }

 

 
  
}