import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Page transition for the whole app: the new page glides in a short way
/// from the reading edge and fades up, while the page underneath drifts back
/// and dims a little. Long, decelerating curves keep it calm.
class SoftPageTransitionsBuilder extends PageTransitionsBuilder {
  const SoftPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 480);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 380);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      SoftTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      );
}

class SoftTransition extends StatelessWidget {
  const SoftTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dir = rtl ? -1.0 : 1.0;

    final inCurve = CurvedAnimation(
        parent: animation, curve: Motion.settle, reverseCurve: Motion.ease.flipped);
    final fade = CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.55, curve: Curves.easeOut),
        reverseCurve: const Interval(0.2, 1, curve: Curves.easeIn));
    final under = CurvedAnimation(parent: secondaryAnimation, curve: Motion.settle);

    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: child,
      builder: (context, child) {
        final t = inCurve.value;
        final s = under.value;
        final dx = (1 - t) * 0.08 * dir - s * 0.035 * dir;
        final scale = (0.985 + 0.015 * t) * (1 - 0.02 * s);
        return FractionalTranslation(
          translation: Offset(dx, 0),
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: fade.value.clamp(0.0, 1.0),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.10 * s),
                  BlendMode.srcATop,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A route with the soft transition, for pushing pages by hand.
class SoftRoute<T> extends PageRouteBuilder<T> {
  SoftRoute({required WidgetBuilder builder, super.settings, bool opaque = true})
      : super(
          opaque: opaque,
          transitionDuration: const Duration(milliseconds: 480),
          reverseTransitionDuration: const Duration(milliseconds: 380),
          pageBuilder: (context, _, _) => builder(context),
          transitionsBuilder: (context, a, s, child) =>
              SoftTransition(animation: a, secondaryAnimation: s, child: child),
        );
}

/// A full-screen fade (splash to home, login to home).
class FadeRoute<T> extends PageRouteBuilder<T> {
  FadeRoute({required WidgetBuilder builder})
      : super(
          transitionDuration: const Duration(milliseconds: 700),
          reverseTransitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (context, _, _) => builder(context),
          transitionsBuilder: (context, a, _, child) {
            final c = CurvedAnimation(parent: a, curve: Motion.settle);
            return FadeTransition(
              opacity: c,
              child: ScaleTransition(
                scale: Tween(begin: 1.03, end: 1.0).animate(c),
                child: child,
              ),
            );
          },
        );
}
