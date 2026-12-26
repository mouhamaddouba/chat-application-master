import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// The app mark: two speech loops woven together by one thread.
/// [progress] draws the thread from 0 to 1 (used by the splash).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 64, this.progress = 1, this.onDark = false});
  final double size;
  final double progress;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _MarkPainter(
          a: onDark ? Colors.white : t.accent,
          b: onDark ? Colors.white.withValues(alpha: 0.72) : t.accent2,
          progress: progress,
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.a, required this.b, required this.progress});
  final Color a;
  final Color b;
  final double progress;

  Path _loop(Size s, {required bool left}) {
    final w = s.width, h = s.height;
    final r = w * 0.27;
    final cx = left ? w * 0.38 : w * 0.62;
    final cy = left ? h * 0.42 : h * 0.58;
    final rect = Rect.fromCenter(center: Offset(cx, cy), width: r * 2, height: r * 2);
    final p = Path()..addArc(rect, left ? math.pi * 0.62 : -math.pi * 0.38, math.pi * 1.72);
    // the little tail of a speech bubble
    final end = p.computeMetrics().first.getTangentForOffset(
        p.computeMetrics().first.length)!.position;
    p.lineTo(end.dx + (left ? -w * 0.07 : w * 0.07), end.dy + (left ? h * 0.12 : -h * 0.12));
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.105;
    for (final left in [true, false]) {
      final path = _loop(size, left: left);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = LinearGradient(colors: left ? [a, b] : [b, a]).createShader(Offset.zero & size);
      for (final m in path.computeMetrics()) {
        final p = progress.clamp(0.0, 1.0);
        canvas.drawPath(m.extractPath(0, m.length * p), paint);
      }
    }
    if (progress > 0.85) {
      final o = ((progress - 0.85) / 0.15).clamp(0.0, 1.0);
      canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.5), size.width * 0.06,
          Paint()..color = a.withValues(alpha: o));
    }
  }

  @override
  bool shouldRepaint(covariant _MarkPainter old) =>
      old.progress != progress || old.a != a || old.b != b;
}
