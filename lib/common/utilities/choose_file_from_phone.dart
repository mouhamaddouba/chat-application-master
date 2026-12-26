import 'package:file_picker/file_picker.dart';

import 'attachment_store.dart';

/// A file the user picked, ready to upload.
class PickedAttachment {
  const PickedAttachment({
    required this.name,
    required this.path,
    required this.size,
  });

  final String name;

  /// A real path on mobile, or a `memory://` key on the web.
  final String path;
  final int size;

  String get extension {
    final dot = name.lastIndexOf('.');
    return dot == -1 ? '' : name.substring(dot + 1).toLowerCase();
  }

  bool get isImage =>
      const {'png', 'jpg', 'jpeg', 'gif', 'webp', 'heic'}.contains(extension);
}

Future<PickedAttachment?> chooseFileFromPhone({bool imagesOnly = false}) async {
  final files = await FilePicker.pickFiles(
    type: imagesOnly ? FileType.image : FileType.any,
  );
  if (files.isEmpty) return null;
  final file = files.single;
  var path = file.path;
  final size = file.lengthSync() ?? await file.length() ?? 0;
  path ??= AttachmentStore.put(file.name, await file.readAsBytes());
  return PickedAttachment(name: file.name, path: path, size: size);
}
