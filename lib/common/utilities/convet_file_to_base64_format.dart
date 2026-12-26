import 'dart:convert';

import 'attachment_store.dart';
import 'read_file_bytes.dart';

String convertFileToBase64Format(String path) {
  final bytes = AttachmentStore.get(path) ?? readFileBytes(path);
  return 'data:image/png;base64,${base64Encode(bytes)}';
}
