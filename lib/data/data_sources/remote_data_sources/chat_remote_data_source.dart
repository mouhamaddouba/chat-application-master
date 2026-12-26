import 'package:chat_application/common/utilities/convet_file_to_base64_format.dart';
import 'package:chat_application/data/core/api_client.dart';
import 'package:chat_application/data/core/api_constants.dart';
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/models/chat_model.dart';
import 'package:chat_application/data/models/file_model.dart';
import 'package:chat_application/data/models/group_model.dart';
import 'package:chat_application/data/models/message_model.dart';
import '../../../main.dart';

abstract class ChatRemoteDataSource {
  Future<ChatModel> fetchChats({required String token});
  Future<List<MessageModel>> fetchOldMessages({
    required String token,
    required String chatId,
    required int offset,
    required int limit,
  });

  Future<List<MessageModel>> fetchArchivedMessages({
    required String token,
    required String chatId,
    required int offset,
    required int limit,
  });

  Future<GroupModel> createNewGroup({
    required String token,
    required String groupName,
    required String descriptionName,
    required List<String> membersIds,
    required String groupLogo,
  });

  Future<FileModel> uploadFile({
    required String token,
    required String filePath,
    required String fileName,
    required String tmpName,
  });
}

class ChatRemoteDataSourceImpl extends ChatRemoteDataSource {
  ApiClient apiClient;

  ChatRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<ChatModel> fetchChats({required String token}) async {
    final chatResponse =
        await apiClient.get(ApiConstants.chatUrl, token: token);
    return ChatModel.fromJson(chatResponse);
  }

  @override
  Future<List<MessageModel>> fetchOldMessages(
      {required String token,
      required String chatId,
      required int offset,
      required int limit}) async {
    final messagesResponse =
        await apiClient.get(ApiConstants.oldMessages, token: token, params: {
      'chatId': chatId,
      'offset': offset,
      'limit': limit,
    });

    final messagesList = (messagesResponse['messages'] as List)
        .map((e) => MessageModel.fromJson(e))
        .toList();
    return messagesList;
  }

  @override
  Future<List<MessageModel>> fetchArchivedMessages(
      {required String token,
      required String chatId,
      required int offset,
      required int limit}) async {
    final messagesResponse = await apiClient
        .get(ApiConstants.archivedMessagesUrl, token: token, params: {
      'chatId': chatId,
      'offset': offset,
      'limit': limit,
    });
    final archivedMessagesList = (messagesResponse['messages'] as List)
        .map((e) => MessageModel.fromJson(e))
        .toList();
    logger.i(messagesResponse['messages']);
    return archivedMessagesList;
  }

  @override
  Future<GroupModel> createNewGroup({
    required String token,
    required String groupName,
    required String descriptionName,
    required List<String> membersIds,
    required String groupLogo,
  }) async {
    String? image;
    if (groupLogo == '') {
      image = null;
    } else {
      image = convertFileToBase64Format(groupLogo);
    }
    final groupResponse = await apiClient.post(ApiConstants.createGroupUrl,
        params: {
          "name": groupName,
          "description": descriptionName,
          "membersIds": membersIds,
          "logo": image,
        },
        token: token);
    if (groupResponse['status'] == 'ok') {
      return GroupModel.fromJson(groupResponse['group']);
    } else {
      throw CreateNewGroupException();
    }
  }

  @override
  Future<FileModel> uploadFile(
      {required String token,
      required String filePath,
      required String fileName,
      required String tmpName}) async {
    final response = await apiClient.postWithFile(ApiConstants.uploadFileUrl,
        fileName: fileName, filePath: filePath, tmpName: tmpName, token: token);
    if (response['status'] == 'ok') {
      return FileModel.fromJson(response['file']);
    } else {
      throw UploadFileException();
    }
  }
}
