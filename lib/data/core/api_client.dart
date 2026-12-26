// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/main.dart';
import 'package:http/http.dart';
import 'api_constants.dart';
import 'package:http_parser/http_parser.dart';

class ApiClient {
  final Client _client;

  ApiClient(this._client);

  dynamic get(String path,
      {Map<dynamic, dynamic>? params = const {}, String token = ''}) async {
    final response = await _client.get(
      Uri.parse(getPath(path, params: params)),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception(response.reasonPhrase);
    }
  }

  dynamic post(String path,
      {Map<dynamic, dynamic>? params, String? token}) async {
    final response = await _client.post(
      Uri.parse(getPath(path)),
      body: jsonEncode(params),
      headers: token == null
          ? {
              'Content-Type': 'application/json',
            }
          : {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw UnauthorisedException();
    } else {
      throw Exception(response.reasonPhrase);
    }
  }

  dynamic postWithFile(String path,
      {String? filePath,
      String? fileName,
      String? tmpName,
      String? token}) async {
    final headers = {"Authorization": 'Bearer $token'};
    var request = MultipartRequest(
      "POST",
      Uri.parse(getPath(path)),
    );
    request.headers.addAll(headers);
    request.fields['name'] = fileName ?? '';
    request.fields['tmp_name'] = tmpName ?? '';
    request.files.add(await MultipartFile.fromPath('file', filePath ?? '',
        contentType: MediaType('application', 'x-tar')));

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    if (response.statusCode == 200 || response.statusCode == 201) {
      logger.i('***(Remotely) Upload File  Successfully');
      final decodeResponse = json.decode(responseBody);
      return decodeResponse;
    } else if (response.statusCode == 401) {
      logger.e(
          '***(Remotely)  Upload File Error ( ${response.statusCode}) :  $responseBody');
      throw UnauthorisedException();
    } else {
      throw Exception(response.reasonPhrase);
    }
  }

  dynamic deleteWithBody(String path, {Map<dynamic, dynamic>? params}) async {
    Request request = Request('DELETE', Uri.parse(getPath(path)));
    request.headers['Content-Type'] = 'application/json';
    request.body = jsonEncode(params);
    final response = await _client.send(request).then(
          (value) => Response.fromStream(value),
        );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw UnauthorisedException();
    } else {
      throw Exception(response.reasonPhrase);
    }
  }

  String getPath(String path, {Map<dynamic, dynamic>? params}) {
    var paramsString = '';
    if (params != null && params.isNotEmpty) {
      params.forEach((key, value) {
        paramsString += '&$key=$value';
      });
    }
    return '${ApiConstants.baseUrl}$path?$paramsString';
  }
}
