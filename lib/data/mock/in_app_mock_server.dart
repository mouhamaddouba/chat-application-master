import 'dart:async';
import 'dart:convert';

import 'package:chat_application/common/utilities/attachment_store.dart';
import 'package:chat_application/data/core/socket_client.dart';
import 'package:http/http.dart' as http;

import 'mock_engine.dart';

/// Runs the demo server inside the app: an [http.Client] for the REST calls
/// and a [SocketTransport] for the live events. Responses take a short,
/// realistic delay so loading states can be seen.
class InAppMockServer {
  InAppMockServer({bool lively = true, Duration latency = const Duration(milliseconds: 380)})
      : engine = MockEngine(lively: lively),
        _latency = latency;

  final MockEngine engine;
  final Duration _latency;
  int _connections = 0;

  /// The base url the app is configured with is ignored; only the path after
  /// `index.php` matters.
  static String routeOf(Uri url) {
    final path = url.path;
    const marker = 'index.php';
    final i = path.indexOf(marker);
    return i == -1 ? path : path.substring(i + marker.length);
  }

  http.Client get httpClient => _MockHttpClient(this);

  SocketTransport connectSocket() => _MockSocketTransport(this, 'c${++_connections}');
}

class _MockHttpClient extends http.BaseClient {
  _MockHttpClient(this.server);

  final InAppMockServer server;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    await Future<void>.delayed(server._latency);
    String? body;
    var fields = <String, String>{};
    String? uploadName;
    var uploadSize = 0;
    String? uploadId;

    if (request is http.Request) {
      body = request.body;
    } else if (request is http.MultipartRequest) {
      fields = Map.of(request.fields);
      if (request.files.isNotEmpty) {
        final file = request.files.first;
        uploadName = file.filename ?? fields['name'];
        final bytes = await file.finalize().toBytes();
        uploadSize = bytes.length;
        uploadId = 'f${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
        final url = 'mock-file://$uploadId/${uploadName ?? 'file'}';
        AttachmentStore.putAt(url, bytes);
      }
    }

    final response = server.engine.handleHttp(
      method: request.method,
      path: InAppMockServer.routeOf(request.url),
      query: request.url.queryParameters,
      authorization: request.headers['Authorization'],
      body: body,
      fields: fields,
      uploadName: uploadName,
      uploadSize: uploadSize,
      uploadId: uploadId,
    );
    final bytes = utf8.encode(response.json);
    return http.StreamedResponse(
      Stream<List<int>>.value(bytes),
      response.status,
      contentLength: bytes.length,
      request: request,
      headers: {'content-type': 'application/json; charset=utf-8'},
      reasonPhrase: response.status == 200 ? 'OK' : 'Error',
    );
  }
}

class _MockSocketTransport implements SocketTransport {
  _MockSocketTransport(this.server, this.id) {
    server.engine.connect(id, (frame) {
      if (!_controller.isClosed) {
        // Deliver like a network would: on a later turn of the event loop.
        scheduleMicrotask(() {
          if (!_controller.isClosed) _controller.add(frame);
        });
      }
    });
  }

  final InAppMockServer server;
  final String id;
  final StreamController<dynamic> _controller = StreamController.broadcast();

  @override
  Stream<dynamic> get stream => _controller.stream;

  @override
  void send(String frame) {
    Future<void>.delayed(const Duration(milliseconds: 120),
        () => server.engine.receive(id, frame));
  }

  @override
  Future<void> close() async {
    server.engine.disconnect(id);
    await _controller.close();
  }
}
