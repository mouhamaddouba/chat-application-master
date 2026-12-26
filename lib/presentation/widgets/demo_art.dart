import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Pictures for the demo server's attachments (`demo://board` and friends),
/// drawn in code so the demo needs no network.
class DemoArt extends StatelessWidget {
  const DemoArt({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DemoArtPainter(name),
        child: const SizedBox.expand(),
      );
}

class _DemoArtPainter extends CustomPainter {
  _DemoArtPainter(this.name);
  final String name;

  @override
  void paint(Canvas canvas, Size size) {
    switch (name) {
      case 'board':
        _board(canvas, size);
      case 'icons':
        _icons(canvas, size);
      case 'palette':
        _palette(canvas, size);
      default:
        _abstract(canvas, size);
    }
  }

  RRect _rr(double l, double t, double w, double h, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), Radius.circular(r));

  void _board(Canvas c, Size s) {
    final bg = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE9E7FB), Color(0xFFF7E9F5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & s);
    c.drawRect(Offset.zero & s, bg);
    // phone
    final pw = s.width * 0.36, ph = s.height * 0.86;
    final px = s.width * 0.5 - pw / 2, py = s.height * 0.07;
    c.drawRRect(_rr(px + 6, py + 10, pw, ph, 22), Paint()..color = const Color(0x22000000));
    c.drawRRect(_rr(px, py, pw, ph, 22), Paint()..color = const Color(0xFFFFFFFF));
    c.drawRRect(_rr(px + pw * 0.08, py + ph * 0.06, pw * 0.84, ph * 0.08, 10),
        Paint()..color = const Color(0xFFEDEBE6));
    final pill = Paint()..color = const Color(0xFF5B5BD6);
    c.drawRRect(_rr(px + pw * 0.10, py + ph * 0.075, pw * 0.38, ph * 0.05, 8), pill);
    final colors = [const Color(0xFF7C83F2), const Color(0xFF39B38A), const Color(0xFFE8885C), const Color(0xFFDE6A8E), const Color(0xFF3E9BD6)];
    for (var i = 0; i < 5; i++) {
      final y = py + ph * (0.2 + i * 0.15);
      c.drawCircle(Offset(px + pw * 0.2, y + ph * 0.04), pw * 0.08, Paint()..color = colors[i]);
      c.drawRRect(_rr(px + pw * 0.34, y + ph * 0.015, pw * 0.5, ph * 0.022, 4), Paint()..color = const Color(0xFF2A2E3A));
      c.drawRRect(_rr(px + pw * 0.34, y + ph * 0.05, pw * 0.36, ph * 0.018, 4), Paint()..color = const Color(0xFFC9CCD6));
    }
    // floating cards
    c.drawRRect(_rr(s.width * 0.06, s.height * 0.22, s.width * 0.22, s.height * 0.2, 16), Paint()..color = const Color(0xCCFFFFFF));
    c.drawRRect(_rr(s.width * 0.09, s.height * 0.27, s.width * 0.14, s.height * 0.03, 6), Paint()..color = const Color(0xFF5B5BD6));
    c.drawRRect(_rr(s.width * 0.09, s.height * 0.33, s.width * 0.1, s.height * 0.025, 6), Paint()..color = const Color(0xFFB46FD8));
    c.drawRRect(_rr(s.width * 0.72, s.height * 0.55, s.width * 0.22, s.height * 0.24, 16), Paint()..color = const Color(0xCCFFFFFF));
    final arc = Paint()
      ..color = const Color(0xFF2E9E78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    c.drawArc(Rect.fromCircle(center: Offset(s.width * 0.83, s.height * 0.67), radius: s.height * 0.07), -math.pi / 2, math.pi * 1.4, false, arc);
  }

  void _icons(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF1C2030));
    final colors = [const Color(0xFF7C83F2), const Color(0xFF39B38A), const Color(0xFFE8885C), const Color(0xFFDE6A8E), const Color(0xFF3E9BD6), const Color(0xFFB46FD8), const Color(0xFFD38B25), const Color(0xFF8D93A3)];
    const cols = 4, rows = 2;
    final cell = math.min(s.width / (cols + 1), s.height / (rows + 1));
    final gapX = (s.width - cols * cell) / (cols + 1);
    final gapY = (s.height - rows * cell) / (rows + 1);
    for (var r = 0; r < rows; r++) {
      for (var k = 0; k < cols; k++) {
        final i = r * cols + k;
        final l = gapX + k * (cell + gapX), t = gapY + r * (cell + gapY);
        c.drawRRect(_rr(l, t, cell, cell, cell * 0.3), Paint()..color = colors[i].withValues(alpha: 0.18));
        final p = Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = cell * 0.07
          ..strokeCap = StrokeCap.round;
        final cx = l + cell / 2, cy = t + cell / 2, rr = cell * 0.2;
        switch (i % 4) {
          case 0:
            c.drawCircle(Offset(cx, cy), rr, p);
          case 1:
            c.drawRRect(_rr(cx - rr, cy - rr, rr * 2, rr * 2, rr * 0.5), p);
          case 2:
            c.drawLine(Offset(cx - rr, cy), Offset(cx + rr, cy), p);
            c.drawLine(Offset(cx, cy - rr), Offset(cx, cy + rr), p);
          default:
            final path = Path()
              ..moveTo(cx - rr, cy + rr * 0.6)
              ..lineTo(cx, cy - rr * 0.8)
              ..lineTo(cx + rr, cy + rr * 0.6)
              ..close();
            c.drawPath(path, p);
        }
      }
    }
  }

  void _palette(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFF7F5F1));
    final colors = [const Color(0xFF2E9E78), const Color(0xFFD38B25), const Color(0xFF8D93A3)];
    final w = s.width / 3.6;
    for (var i = 0; i < 3; i++) {
      final l = s.width * 0.08 + i * (w + s.width * 0.05);
      c.drawRRect(_rr(l, s.height * 0.16, w, s.height * 0.56, 22), Paint()..color = colors[i]);
      c.drawRRect(_rr(l + w * 0.14, s.height * 0.78, w * 0.72, s.height * 0.05, 6), Paint()..color = const Color(0xFF2A2E3A).withValues(alpha: 0.75));
    }
  }

  void _abstract(Canvas c, Size s) {
    c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = const LinearGradient(colors: [Color(0xFF5B5BD6), Color(0xFFB46FD8)])
              .createShader(Offset.zero & s));
  }

  @override
  bool shouldRepaint(covariant _DemoArtPainter old) => old.name != name;
}
