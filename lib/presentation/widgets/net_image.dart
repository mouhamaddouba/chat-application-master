import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/common/utilities/attachment_store.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_art.dart';

/// Shows an image from any url the app meets: http(s), `data:` urls,
/// in-memory uploads (`memory://`, `mock-file://`) and the demo server's
/// drawn pictures (`demo://`). [fallback] is shown when nothing loads.
class NetImage extends StatelessWidget {
  const NetImage({
    super.key,
    required this.url,
    required this.fallback,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final Widget fallback;
  final BoxFit fit;

  static Uint8List? _dataBytes(String url) {
    final comma = url.indexOf(',');
    if (!url.startsWith('data:') || comma == -1) return null;
    try {
      return base64Decode(url.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }

  static bool canShow(String? url) {
    if (url == null || url.isEmpty || url == 'null') return false;
    return url.startsWith('http') ||
        url.startsWith('data:') ||
        url.startsWith('demo://') ||
        AttachmentStore.get(url) != null;
  }

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty || u == 'null') return fallback;
    if (u.startsWith('demo://')) {
      return DemoArt(name: u.substring(7));
    }
    final memory = AttachmentStore.get(u) ?? _dataBytes(u);
    if (memory != null) {
      return Image.memory(memory, fit: fit, gaplessPlayback: true,
          errorBuilder: (_, _, _) => fallback);
    }
    if (u.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: u,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 380),
        fadeInCurve: Curves.easeOut,
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      );
    }
    return fallback;
  }
}
