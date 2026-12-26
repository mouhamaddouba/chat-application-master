// Stand-in for the TeleworkPro server, for local development.
//
//   cd backend && dart run bin/server.dart --port 8080
//
// Then run the app against it:
//   flutter run --dart-define=USE_MOCK_API=false \
//     --dart-define=API_BASE_URL=http://10.0.2.2:8080/server/web/index.php \
//     --dart-define=SOCKET_URL=ws://10.0.2.2:8080/ws
//
// It runs the same engine as the app's built-in demo mode
// (lib/data/mock/mock_engine.dart), so routes, payloads and demo data match.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../lib/data/mock/mock_engine.dart';

Future<void> main(List<String> args) async {
  final port = _argValue(args, '--port') ??
      int.tryParse(Platform.environment['PORT'] ?? '') ??
      8080;
  final lively = !args.contains('--quiet');
  final files = <String, List<int>>{};
  late final String publicBase;

  final engine = MockEngine(
    lively: lively,
    fileUrl: (id, name) => '$publicBase/files/$id/${Uri.encodeComponent(name)}',
  );

  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  publicBase = Platform.environment['PUBLIC_URL'] ?? 'http://localhost:$port';
  stdout.writeln('TeleworkPro stand-in server on http://0.0.0.0:$port');
  stdout.writeln('  REST:      $publicBase/server/web/index.php');
  stdout.writeln('  WebSocket: ${publicBase.replaceFirst('http', 'ws')}/ws');
  stdout.writeln('  Demo login: demo@telework.app / ${MockEngine.password}');

  var connections = 0;
  await for (final request in server) {
    _cors(request.response);
    try {
      if (request.method == 'OPTIONS') {
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();
        continue;
      }
      final path = request.uri.path;
      if (path == '/ws' && WebSocketTransformer.isUpgradeRequest(request)) {
        final socket = await WebSocketTransformer.upgrade(request);
        final id = 'ws${++connections}';
        engine.connect(id, (frame) => socket.add(frame));
        socket.listen(
          (frame) => engine.receive(id, '$frame'),
          onDone: () => engine.disconnect(id),
          onError: (_) => engine.disconnect(id),
        );
        continue;
      }
      if (path.startsWith('/files/')) {
        final id = path.split('/')[2];
        final bytes = files[id];
        if (bytes == null) {
          request.response.statusCode = HttpStatus.notFound;
        } else {
          request.response.add(bytes);
        }
        await request.response.close();
        continue;
      }
      if (path == '/' || path == '/health') {
        _json(request.response, 200, {'status': 'ok', 'name': 'telework-stand-in'});
        await request.response.close();
        continue;
      }

      const marker = 'index.php';
      final i = path.indexOf(marker);
      final route = i == -1 ? path : path.substring(i + marker.length);
      final contentType = request.headers.contentType;

      MockHttpResponse response;
      if (contentType?.mimeType == 'multipart/form-data') {
        final upload = await _readMultipart(request, contentType!);
        final id = 'f${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
        if (upload.bytes != null) files[id] = upload.bytes!;
        response = engine.handleHttp(
          method: request.method,
          path: route,
          authorization: request.headers.value('authorization'),
          fields: upload.fields,
          uploadName: upload.fileName,
          uploadSize: upload.bytes?.length ?? 0,
          uploadId: id,
        );
      } else {
        final body = await utf8.decoder.bind(request).join();
        response = engine.handleHttp(
          method: request.method,
          path: route,
          query: request.uri.queryParameters,
          authorization: request.headers.value('authorization'),
          body: body,
        );
      }
      _json(request.response, response.status, response.body);
      await request.response.close();
    } catch (e) {
      try {
        _json(request.response, 500, {'status': 'error', 'message': '$e'});
        await request.response.close();
      } catch (_) {}
    }
  }
}

int? _argValue(List<String> args, String name) {
  final i = args.indexOf(name);
  if (i == -1 || i + 1 >= args.length) return null;
  return int.tryParse(args[i + 1]);
}

void _cors(HttpResponse response) {
  response.headers
    ..set('Access-Control-Allow-Origin', '*')
    ..set('Access-Control-Allow-Headers', 'Authorization, Content-Type')
    ..set('Access-Control-Allow-Methods', 'GET, POST, DELETE, OPTIONS');
}

void _json(HttpResponse response, int status, Map<String, dynamic> body) {
  response.statusCode = status;
  response.headers.contentType = ContentType.json;
  response.write(jsonEncode(body));
}

class _Upload {
  final Map<String, String> fields = {};
  String? fileName;
  List<int>? bytes;
}

/// A tiny multipart/form-data reader, enough for the app's upload request.
Future<_Upload> _readMultipart(HttpRequest request, ContentType type) async {
  final boundary = type.parameters['boundary'];
  final upload = _Upload();
  if (boundary == null) return upload;
  final body = await request.fold<List<int>>(<int>[], (a, b) => a..addAll(b));
  final marker = utf8.encode('--$boundary');
  var start = _indexOf(body, marker, 0);
  while (start != -1) {
    final partStart = start + marker.length + 2; // skip CRLF
    final next = _indexOf(body, marker, partStart);
    if (next == -1) break;
    final part = body.sublist(partStart, next - 2); // drop CRLF before marker
    final split = _indexOf(part, utf8.encode('\r\n\r\n'), 0);
    if (split != -1) {
      final headers = utf8.decode(part.sublist(0, split), allowMalformed: true);
      final content = part.sublist(split + 4);
      final name = RegExp(r'name="([^"]*)"').firstMatch(headers)?.group(1);
      final file = RegExp(r'filename="([^"]*)"').firstMatch(headers)?.group(1);
      if (file != null) {
        upload.fileName = file;
        upload.bytes = content;
      } else if (name != null) {
        upload.fields[name] = utf8.decode(content, allowMalformed: true);
      }
    }
    start = next;
  }
  return upload;
}

int _indexOf(List<int> data, List<int> pattern, int from) {
  outer:
  for (var i = from; i <= data.length - pattern.length; i++) {
    for (var j = 0; j < pattern.length; j++) {
      if (data[i + j] != pattern[j]) continue outer;
    }
    return i;
  }
  return -1;
}
