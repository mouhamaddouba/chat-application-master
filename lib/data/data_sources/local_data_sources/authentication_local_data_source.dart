import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/tables/user_table.dart';
import 'package:chat_application/main.dart';
import 'package:hive/hive.dart';

abstract class AuthenticationLocalDataSource {
  Future<UserTable?> getUserData();
  Future<bool> saveUserData({required UserTable user});
  Future<bool> deleteUserData();
  Future<bool> saveUserToken({required String token});
  Future<bool> deleteUserToken();
  Future<String?> getUserToken();
}

class AuthenticationLocalDataSourceImpl extends AuthenticationLocalDataSource {
  @override
  Future<bool> deleteUserData() async {
    try {
      final movieBox = await Hive.openBox('userBox');
      await movieBox.delete('user');
      logger.i('Delete User Data Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete User Data Failure from Local');
      throw DeleteUserDataException();
    }
  }

  @override
  Future<bool> deleteUserToken() async {
    try {
      final movieBox = await Hive.openBox('userToken');
      await movieBox.delete('token');
      logger.i('Delete Token Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete Token Failure from Local');
      throw DeleteTokenException();
    }
  }

  @override
  Future<UserTable?> getUserData() async {
    try {
      final movieBox = await Hive.openBox('userBox');
      if (movieBox.isNotEmpty) {
        final user = await movieBox.get('user');
        logger.i('Get User Data Successfully from Local');
        return user;
      } else {
        logger.w('There is no User Data in Local');
        return null;
      }
    } catch (e) {
      logger.e('Get User Data Failure from Local');
      throw GetUserDataException();
    }
  }

  @override
  Future<String?> getUserToken() async {
    try {
      final movieBox = await Hive.openBox('userToken');
      final token = await movieBox.get('token');
      if (token != null) {
        logger.i('Get Token Successfully from Local');
        return token;
      } else {
        logger.w('There is no Token Saved in Local');
        return null;
      }
    } catch (e) {
      logger.e('Get Token Failure from Local');
      throw GetTokenException();
    }
  }

  @override
  Future<bool> saveUserData({required UserTable user}) async {
    try {
      final movieBox = await Hive.openBox('userBox');
      await movieBox.put('user', user);
      logger.i('Save User Data Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save User Data Failure in Local');
      throw SaveUserDataException();
    }
  }

  @override
  Future<bool> saveUserToken({required String token}) async {
    try {
      final movieBox = await Hive.openBox('userToken');
      await movieBox.put('token', token);
      logger.i('Save Token Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save Token Failure in Local');
      throw SaveTokenException();
    }
  }
}
