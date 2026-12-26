import 'dart:io';
import 'dart:typed_data';

Uint8List readFileBytes(String path) {
  final file = File(path);
  return file.existsSync() ? file.readAsBytesSync() : Uint8List(0);
}
