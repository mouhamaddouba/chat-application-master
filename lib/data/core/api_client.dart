import 'dart:convert';

import 'package:chat_application/common/utilities/attachment_store.dart';
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/main.dart';
import 'package:http/http.dart';

import 'api_constants.dart';

class ApiClient {
  final Client _client;

  ApiClient(this._client);

  Map<String, String> _headers(String? token) => {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  dynamic _decode(Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else if (response.statusCode == 401) {
      throw UnauthorisedException();
    }
    throw Exception(response.reasonPhrase);
  }

  dynamic get(String path,
      {Map<dynamic, dynamic>? params = const {}, String token = ''}) async {
    final response = await _client.get(
      Uri.parse(getPath(path, params: params)),
      headers: _headers(token),
    );
    return _decode(response);
  }

  dynamic post(String path,
      {Map<dynamic, dynamic>? params, String? token}) async {
    final response = await _client.post(
      Uri.parse(getPath(path)),
      body: jsonEncode(params),
      headers: _headers(token),
    );
    return _decode(response);
  }

  dynamic postWithFile(String path,
      {String? filePath,
      String? fileName,
      String? tmpName,
      String? token}) async {
    final request = MultipartRequest('POST', Uri.parse(getPath(path)));
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['name'] = fileName ?? '';
    request.fields['tmp_name'] = tmpName ?? '';
    final memory = AttachmentStore.get(filePath);
    final contentType = MediaType('application', 'octet-stream');
    request.files.add(memory != null
        ? MultipartFile.fromBytes('file', memory,
            filename: fileName, contentType: contentType)
        : await MultipartFile.fromPath('file', filePath ?? '',
            filename: fileName, contentType: contentType));

    final response = await _client.send(request);
    final responseBody = await response.stream.bytesToString();
    if (response.statusCode == 200 || response.statusCode == 201) {
      logger.i('***(Remotely) Upload File Successfully');
      return json.decode(responseBody);
    } else if (response.statusCode == 401) {
      logger.e('***(Remotely) Upload File Error (${response.statusCode})');
      throw UnauthorisedException();
    }
    throw Exception(response.reasonPhrase);
  }

  dynamic deleteWithBody(String path, {Map<dynamic, dynamic>? params}) async {
    final request = Request('DELETE', Uri.parse(getPath(path)));
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode(params);
    final response =
        await _client.send(request).then((value) => Response.fromStream(value));
    return _decode(response);
  }

  String getPath(String path, {Map<dynamic, dynamic>? params}) {
    final query = <String, String>{};
    params?.forEach((key, value) => query['$key'] = '$value');
    final base = '${ApiConstants.baseUrl}$path';
    if (query.isEmpty) return base;
    return '$base?${Uri(queryParameters: query).query}';
  }
}
