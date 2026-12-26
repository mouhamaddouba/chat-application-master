import 'package:material_ui/material_ui.dart';

/// The "Loom" palette: warm paper, deep ink, one indigo thread and three
/// status colours. Read it with `context.tokens`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.canvas,
    required this.surface,
    required this.surfaceAlt,
    required this.sunken,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.line,
    required this.accent,
    required this.accent2,
    required this.accentSoft,
    required this.onAccent,
    required this.open,
    required this.closed,
    required this.archived,
    required this.danger,
    required this.like,
    required this.online,
    required this.shadow,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceAlt;
  final Color sunken;
  final Color ink;
  final Color inkSoft;
  final Color inkFaint;
  final Color line;
  final Color accent;
  final Color accent2;
  final Color accentSoft;
  final Color onAccent;
  final Color open;
  final Color closed;
  final Color archived;
  final Color danger;
  final Color like;
  final Color online;
  final Color shadow;

  static const light = AppTokens(
    canvas: Color(0xFFF4F2EE),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF9F8F5),
    sunken: Color(0xFFECE9E3),
    ink: Color(0xFF1A1E2B),
    inkSoft: Color(0xFF5B6172),
    inkFaint: Color(0xFF9CA1AE),
    line: Color(0xFFE6E2DA),
    accent: Color(0xFF5B5BD6),
    accent2: Color(0xFFB46FD8),
    accentSoft: Color(0xFFEAEAFB),
    onAccent: Color(0xFFFFFFFF),
    open: Color(0xFF2E9E78),
    closed: Color(0xFFD38B25),
    archived: Color(0xFF8D93A3),
    danger: Color(0xFFDC4F5C),
    like: Color(0xFFE5476E),
    online: Color(0xFF34C77B),
    shadow: Color(0x1A2B2540),
  );

  static const dark = AppTokens(
    canvas: Color(0xFF0F1117),
    surface: Color(0xFF181B24),
    surfaceAlt: Color(0xFF1D212B),
    sunken: Color(0xFF232733),
    ink: Color(0xFFEDEFF5),
    inkSoft: Color(0xFFA7ADBC),
    inkFaint: Color(0xFF6C7385),
    line: Color(0xFF2A2F3B),
    accent: Color(0xFF8189F2),
    accent2: Color(0xFFCB93EA),
    accentSoft: Color(0xFF262A4C),
    onAccent: Color(0xFFFFFFFF),
    open: Color(0xFF46C496),
    closed: Color(0xFFEAA645),
    archived: Color(0xFF7E8597),
    danger: Color(0xFFF0707B),
    like: Color(0xFFFF6F92),
    online: Color(0xFF45D98C),
    shadow: Color(0x66000000),
  );

  /// The one gradient of the app, used sparingly (brand mark, send button).
  LinearGradient get thread => LinearGradient(
        colors: [accent, accent2],
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
      );

  Color statusColor(String? status) => switch (status) {
        'close' => closed,
        'archive' => archived,
        _ => open,
      };

  List<BoxShadow> get softShadow => [
        BoxShadow(color: shadow, blurRadius: 30, offset: const Offset(0, 12)),
      ];

  List<BoxShadow> get liftShadow => [
        BoxShadow(color: shadow, blurRadius: 44, offset: const Offset(0, 18)),
      ];

  @override
  AppTokens copyWith() => this;

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppTokens(
      canvas: c(canvas, other.canvas),
      surface: c(surface, other.surface),
      surfaceAlt: c(surfaceAlt, other.surfaceAlt),
      sunken: c(sunken, other.sunken),
      ink: c(ink, other.ink),
      inkSoft: c(inkSoft, other.inkSoft),
      inkFaint: c(inkFaint, other.inkFaint),
      line: c(line, other.line),
      accent: c(accent, other.accent),
      accent2: c(accent2, other.accent2),
      accentSoft: c(accentSoft, other.accentSoft),
      onAccent: c(onAccent, other.onAccent),
      open: c(open, other.open),
      closed: c(closed, other.closed),
      archived: c(archived, other.archived),
      danger: c(danger, other.danger),
      like: c(like, other.like),
      online: c(online, other.online),
      shadow: c(shadow, other.shadow),
    );
  }
}

extension TokensX on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
  TextTheme get text => Theme.of(this).textTheme;
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}

/// Spacing and radii.
class Gap {
  Gap._();
  static const double xs = 4, s = 8, m = 12, l = 16, xl = 20, xxl = 28;
  static const double radiusS = 12, radiusM = 18, radiusL = 24, radiusXL = 30;
}
