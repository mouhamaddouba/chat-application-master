import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_localizations.dart';
import 'app_keys.dart';

OverlayEntry? _current;
Timer? _timer;

/// A calm pill that rises from the bottom and fades away. Works from
/// anywhere (repositories and cubits too). [message] may be a translation
/// key; it is translated when one exists.
void showToastMessage({String? message, Color? color}) {
  final navigator = appNavigatorKey.currentState;
  final overlay = navigator?.overlay;
  if (overlay == null || message == null || message.isEmpty) return;
  final context = overlay.context;
  final text = AppLocalizations.of(context)?.translate(message) ?? message;

  _timer?.cancel();
  _current?.remove();
  final entry = OverlayEntry(builder: (_) => _Toast(text: text, accent: color));
  _current = entry;
  overlay.insert(entry);
  _timer = Timer(const Duration(milliseconds: 2600), () {
    if (_current == entry) {
      entry.remove();
      _current = null;
    }
  });
}

class _Toast extends StatefulWidget {
  const _Toast({required this.text, this.accent});
  final String text;
  final Color? accent;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _opacity(double t) {
    if (t < 0.14) return Curves.easeOutCubic.transform(t / 0.14);
    if (t > 0.86) return 1 - Curves.easeInCubic.transform((t - 0.86) / 0.14);
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final bottom = MediaQuery.of(context).padding.bottom + 96;
    return Positioned(
      left: 24,
      right: 24,
      bottom: bottom,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            final t = _c.value;
            final rise = t < 0.18
                ? 18 * (1 - Curves.easeOutQuart.transform(t / 0.18))
                : 0.0;
            return Opacity(
              opacity: _opacity(t),
              child: Transform.translate(offset: Offset(0, rise), child: child),
            );
          },
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF2A2E3A) : const Color(0xFF1C2030),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 24,
                        offset: Offset(0, 10)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: widget.accent ?? const Color(0xFF8B93F8),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.text,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
