import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view.dart';

import '../../motion/motion.dart';
import '../../widgets/kit.dart';
import '../../widgets/net_image.dart';

/// Opens an image full screen; drag it down to close.
class PhotoRoute extends PageRouteBuilder<void> {
  PhotoRoute({required String url, required String heroTag, String? title})
      : super(
          opaque: false,
          barrierColor: Colors.transparent,
          transitionDuration: const Duration(milliseconds: 460),
          reverseTransitionDuration: const Duration(milliseconds: 360),
          pageBuilder: (context, _, _) => PhotoScreen(url: url, heroTag: heroTag, title: title),
          transitionsBuilder: (context, a, _, child) =>
              FadeTransition(opacity: CurvedAnimation(parent: a, curve: Motion.ease), child: child),
        );
}

class PhotoScreen extends StatefulWidget {
  const PhotoScreen({super.key, required this.url, required this.heroTag, this.title});
  final String url;
  final String heroTag;
  final String? title;

  @override
  State<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<PhotoScreen> {
  double _drag = 0;

  @override
  Widget build(BuildContext context) {
    final fade = (1 - (_drag.abs() / 400)).clamp(0.0, 1.0);
    final provider = _provider();
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.94 * fade),
      body: GestureDetector(
        onVerticalDragUpdate: (d) => setState(() => _drag += d.delta.dy),
        onVerticalDragEnd: (d) {
          if (_drag.abs() > 120 || d.velocity.pixelsPerSecond.dy.abs() > 900) {
            Navigator.pop(context);
          } else {
            setState(() => _drag = 0);
          }
        },
        child: Stack(
          children: [
            AnimatedContainer(
              duration: _drag == 0 ? Motion.base : Duration.zero,
              curve: Motion.settle,
              transform: Matrix4.translationValues(0, _drag, 0),
              child: Center(
                child: Hero(
                  tag: widget.heroTag,
                  child: provider == null
                      ? AspectRatio(
                          aspectRatio: 16 / 10,
                          child: NetImage(url: widget.url, fallback: const SizedBox()),
                        )
                      : PhotoView(
                          imageProvider: provider,
                          backgroundDecoration: const BoxDecoration(color: Colors.transparent),
                          minScale: PhotoViewComputedScale.contained,
                          maxScale: PhotoViewComputedScale.covered * 3,
                        ),
                ),
              ),
            ),
            SafeArea(
              child: Opacity(
                opacity: fade,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      IconBtn(
                        icon: Icons.close_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(widget.title ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider? _provider() {
    final u = widget.url;
    if (u.startsWith('http')) return NetworkImage(u);
    return null; // demo and in-memory pictures are drawn by NetImage
  }
}
