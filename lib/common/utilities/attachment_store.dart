import 'dart:typed_data';

/// Keeps picked file bytes in memory, keyed by a `memory://` path.
///
/// On the web a picked file has no path on disk, and the in-app demo server
/// keeps uploads in memory too. Both use this store, so the rest of the app
/// can keep passing plain string paths and urls around.
class AttachmentStore {
  AttachmentStore._();

  static final Map<String, Uint8List> _bytes = {};
  static int _seq = 0;

  static String put(String name, Uint8List bytes) {
    final key = 'memory://${++_seq}/$name';
    _bytes[key] = bytes;
    return key;
  }

  static void putAt(String key, Uint8List bytes) => _bytes[key] = bytes;

  static Uint8List? get(String? key) => key == null ? null : _bytes[key];

  static bool isMemory(String? key) =>
      key != null && (key.startsWith('memory://') || key.startsWith('mock-file://'));
}
