import 'package:chat_application/data/core/api_client.dart';
import 'package:chat_application/data/core/api_constants.dart';
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/models/user_model.dart';

abstract class AuthenticationRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
}

class AuthenticationRemoteDataSourceImpl
    extends AuthenticationRemoteDataSource {
  ApiClient apiClient;

  AuthenticationRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<UserModel> login(
      {required String email, required String password}) async {
    final userResponse = await apiClient.post(ApiConstants.loginUrl,
        params: {'email': email, 'password': password});
    if (userResponse['status'] == 'ok') {
      return UserModel.fromJson(
          userResponse['user'], userResponse['access_token']);
    } else {
      throw EmailOrPasswordException();
    }
  }
}
