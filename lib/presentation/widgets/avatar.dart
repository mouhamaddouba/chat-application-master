import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../theme/tokens.dart';
import 'net_image.dart';

/// Soft pastel pairs; each person keeps the same pair (picked from their id).
const _pairs = <List<Color>>[
  [Color(0xFF7C83F2), Color(0xFFB98CF0)],
  [Color(0xFF39B38A), Color(0xFF8BD8A8)],
  [Color(0xFFE8885C), Color(0xFFF3BE7A)],
  [Color(0xFFDE6A8E), Color(0xFFF0A3B8)],
  [Color(0xFF3E9BD6), Color(0xFF86C9EE)],
  [Color(0xFFB0804E), Color(0xFFDDB386)],
  [Color(0xFF6C7A92), Color(0xFFA6B2C6)],
  [Color(0xFF9C6AD6), Color(0xFFD1A6F1)],
];

List<Color> avatarColors(String seed) {
  var h = 0;
  for (final c in seed.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return _pairs[h % _pairs.length];
}

String initialsOf(String? name) {
  final parts = (name ?? '').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '؟';
  if (parts.length == 1) return parts.first.characters.first;
  return '${parts.first.characters.first}${parts[1].characters.first}';
}

/// A round avatar: the photo when there is one, otherwise soft initials.
/// Groups get a rounded square with a woven emblem.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.seed,
    required this.name,
    this.url,
    this.size = 44,
    this.online,
    this.isGroup = false,
    this.ring = false,
  });

  final String seed;
  final String? name;
  final String? url;
  final double size;

  /// null hides the presence dot.
  final bool? online;
  final bool isGroup;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final colors = avatarColors(seed.isEmpty ? (name ?? '') : seed);
    final radius = isGroup ? BorderRadius.circular(size * 0.32) : BorderRadius.circular(size);
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: isGroup
            ? Icon(Icons.forum_rounded, color: Colors.white.withValues(alpha: 0.95), size: size * 0.46)
            : Text(
                initialsOf(name),
                style: TextStyle(
                  fontFamily: 'IBMPlexSansArabic',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: size * 0.36,
                  height: 1,
                ),
              ),
      ),
    );

    Widget face = ClipRRect(
      borderRadius: radius,
      child: SizedBox.square(
        dimension: size,
        child: NetImage(url: url, fallback: fallback),
      ),
    );
    if (ring) {
      face = Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          borderRadius: isGroup ? BorderRadius.circular(size * 0.36) : BorderRadius.circular(size),
          gradient: t.thread,
        ),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: isGroup ? BorderRadius.circular(size * 0.34) : BorderRadius.circular(size),
          ),
          child: face,
        ),
      );
    }
    if (online == null) return face;
    final dot = size * 0.28;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        face,
        PositionedDirectional(
          end: -1,
          bottom: -1,
          child: AnimatedScale(
            scale: online! ? 1 : 0,
            duration: Motion.base,
            curve: online! ? Curves.easeOutBack : Curves.easeIn,
            child: Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: t.online,
                shape: BoxShape.circle,
                border: Border.all(color: t.surface, width: dot * 0.22),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
