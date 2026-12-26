import 'package:material_ui/material_ui.dart';

/// One place for timing. Everything moves on long, decelerating curves so
/// motion feels calm: things arrive quickly and settle slowly.
class Motion {
  Motion._();

  static const quick = Duration(milliseconds: 180);
  static const short = Duration(milliseconds: 260);
  static const base = Duration(milliseconds: 380);
  static const gentle = Duration(milliseconds: 520);
  static const slow = Duration(milliseconds: 760);

  /// Fast start, very soft landing (like iOS sheets).
  static const Curve settle = Cubic(0.16, 1, 0.3, 1);

  /// A softer settle for small things.
  static const Curve ease = Cubic(0.22, 1, 0.36, 1);

  /// Symmetric, for things that move and come back.
  static const Curve inOut = Cubic(0.65, 0, 0.35, 1);

  /// For leaving: starts gently, ends quickly.
  static const Curve exit = Cubic(0.55, 0, 1, 0.45);

  /// A spring with a hint of bounce, for presses and pops.
  static const spring = SpringDescription(mass: 1, stiffness: 420, damping: 26);

  /// True when the system asks for less motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Delay for the [index]th item of a list that animates in.
  static Duration stagger(int index, {int stepMs = 45, int max = 9}) =>
      Duration(milliseconds: stepMs * index.clamp(0, max));
}
