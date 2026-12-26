import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../motion/soft_route.dart';
import 'tokens.dart';

class AppTheme {
  AppTheme._();

  static const font = 'IBMPlexSansArabic';

  static ThemeData light() => _build(AppTokens.light, Brightness.light);
  static ThemeData dark() => _build(AppTokens.dark, Brightness.dark);

  static TextTheme _text(AppTokens t) {
    TextStyle s(double size, FontWeight w, {double h = 1.45, Color? c, double ls = 0}) =>
        TextStyle(
          fontFamily: font,
          fontSize: size,
          fontWeight: w,
          height: h,
          color: c ?? t.ink,
          letterSpacing: ls,
          fontFamilyFallback: const ['NotoSansJP', 'NotoColorEmoji'],
        );
    return TextTheme(
      displaySmall: s(30, FontWeight.w700, h: 1.25, ls: -0.4),
      headlineMedium: s(26, FontWeight.w700, h: 1.25, ls: -0.3),
      headlineSmall: s(22, FontWeight.w600, h: 1.3, ls: -0.2),
      titleLarge: s(19, FontWeight.w600, h: 1.35),
      titleMedium: s(16, FontWeight.w600, h: 1.4),
      titleSmall: s(14, FontWeight.w600, h: 1.4),
      bodyLarge: s(15.5, FontWeight.w400, h: 1.6),
      bodyMedium: s(14, FontWeight.w400, h: 1.55, c: t.inkSoft),
      bodySmall: s(12.5, FontWeight.w400, h: 1.45, c: t.inkFaint),
      labelLarge: s(14.5, FontWeight.w600, h: 1.2),
      labelMedium: s(13, FontWeight.w500, h: 1.2, c: t.inkSoft),
      labelSmall: s(11.5, FontWeight.w600, h: 1.2, c: t.inkFaint, ls: 0.2),
    );
  }

  static ThemeData _build(AppTokens t, Brightness b) {
    final scheme = ColorScheme(
      brightness: b,
      primary: t.accent,
      onPrimary: t.onAccent,
      secondary: t.accent2,
      onSecondary: t.onAccent,
      error: t.danger,
      onError: Colors.white,
      surface: t.surface,
      onSurface: t.ink,
    );
    final text = _text(t);
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      fontFamily: font,
      textTheme: text,
      scaffoldBackgroundColor: t.canvas,
      canvasColor: t.canvas,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: t.ink.withValues(alpha: 0.03),
      dividerColor: t.line,
      extensions: [t],
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: SoftPageTransitionsBuilder(),
        TargetPlatform.iOS: SoftPageTransitionsBuilder(),
        TargetPlatform.macOS: SoftPageTransitionsBuilder(),
        TargetPlatform.linux: SoftPageTransitionsBuilder(),
        TargetPlatform.windows: SoftPageTransitionsBuilder(),
        TargetPlatform.fuchsia: SoftPageTransitionsBuilder(),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: t.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: t.ink,
        systemOverlayStyle: b == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.accent,
        selectionColor: t.accent.withValues(alpha: 0.22),
        selectionHandleColor: t.accent,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Gap.radiusL)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Gap.radiusM)),
        textStyle: text.labelLarge,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: t.accent),
    );
  }
}
