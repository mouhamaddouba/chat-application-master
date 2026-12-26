import 'dart:async';
import 'dart:convert';

import 'package:chat_application/data/core/socket_constant.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../main.dart';

/// One open socket connection: incoming frames and a way to send.
abstract class SocketTransport {
  Stream<dynamic> get stream;
  void send(String frame);
  Future<void> close();
}

/// The real server, over a WebSocket.
class WebSocketTransport implements SocketTransport {
  WebSocketTransport(Uri uri) : _channel = WebSocketChannel.connect(uri);

  final WebSocketChannel _channel;

  @override
  Stream<dynamic> get stream => _channel.stream;

  @override
  void send(String frame) => _channel.sink.add(frame);

  @override
  Future<void> close() async => _channel.sink.close();
}

typedef SocketConnector = SocketTransport Function();

/// Sends `{"action": ..., "data": ...}` frames and hands every decoded
/// `{"type": ...}` frame from the server to a listener.
class SocketClient {
  SocketClient({SocketConnector? connector})
      : _connector = connector ??
            (() => WebSocketTransport(Uri.parse(SocketConstant.baseSocketUrl)));

  final SocketConnector _connector;
  SocketTransport? _transport;
  StreamSubscription<dynamic>? _subscription;
  final List<String> _pending = [];

  bool get isOpen => _transport != null;

  void emit({required String event, required String data}) {
    final frame = '{"action":"$event","data":$data}';
    logger.t(frame);
    final transport = _transport;
    if (transport == null) {
      _pending.add(frame);
    } else {
      transport.send(frame);
    }
  }

  void startListening({required void Function(dynamic data) onDataReceived}) {
    closeConnection();
    try {
      final transport = _connector();
      _transport = transport;
      _subscription = transport.stream.listen(
        (response) {
          try {
            onDataReceived(json.decode('$response'));
          } catch (e) {
            logger.e('Bad socket frame: $e');
          }
        },
        onError: (error) => logger.e(error),
        onDone: () {
          if (identical(_transport, transport)) _transport = null;
        },
      );
      for (final frame in List<String>.from(_pending)) {
        transport.send(frame);
      }
      _pending.clear();
    } catch (e) {
      logger.e('Socket connect failed: $e');
      _transport = null;
    }
  }

  void closeConnection() {
    _subscription?.cancel();
    _subscription = null;
    _transport?.close();
    _transport = null;
  }
}
