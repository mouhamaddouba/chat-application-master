import 'dart:convert';
import 'package:chat_application/data/core/socket_constant.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../main.dart';

class SocketClient {
  WebSocketChannel? channel;

  void emit({required String event, required String data}) {
    logger.v('{"action":"$event","data":$data}');
    channel?.sink.add('{"action":"$event","data":$data}');
  }

  void on({required String event, required Function onDataReceived}) {
    channel?.stream.listen(
      (response) {
        final decodeResponse = json.decode(response);
        if (decodeResponse['type'] == event) {
          onDataReceived(decodeResponse);
        }
      },
      onError: (error) {
        logger.e(error);
      },
    );
  }

  void startListening({required Function onDataReceived}) {
    channel = WebSocketChannel.connect(
      Uri.parse(SocketConstant.baseSocketUrl),
    );
    channel?.stream.listen(
      (response) {
        final decodeResponse = json.decode(response);
        logger.w(decodeResponse);
        onDataReceived(decodeResponse);
      },
      onError: (error) {
        logger.e(error);
      },
    );
  }

  void closeConnection() {
    if (channel != null) {
      channel?.sink.close();
    }
  }
}
