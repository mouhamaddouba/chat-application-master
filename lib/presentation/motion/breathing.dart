import 'package:material_ui/material_ui.dart';

/// Slowly pulses opacity: used by loading skeletons.
class Breathing extends StatefulWidget {
  const Breathing({super.key, required this.child, this.period = const Duration(milliseconds: 1600)});
  final Widget child;
  final Duration period;

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.period)..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: 0.45, end: 1.0)
            .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOutSine)),
        child: widget.child,
      );
}
