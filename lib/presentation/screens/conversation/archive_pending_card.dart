import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme/tokens.dart';

/// Shown in place of a discussion for five seconds after "Archive": a ring
/// empties while there is still time to undo, then the card folds away.
class ArchivePendingCard extends StatefulWidget {
  const ArchivePendingCard({super.key, required this.onUndo, required this.onDone});
  final VoidCallback onUndo;
  final VoidCallback onDone;

  @override
  State<ArchivePendingCard> createState() => _ArchivePendingCardState();
}

class _ArchivePendingCardState extends State<ArchivePendingCard> with TickerProviderStateMixin {
  late final AnimationController _ring =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))..forward();
  late final AnimationController _fold =
      AnimationController(vsync: this, duration: Motion.gentle, value: 1);

  @override
  void initState() {
    super.initState();
    _ring.addStatusListener((s) async {
      if (s == AnimationStatus.completed && mounted) {
        await _fold.animateTo(0, curve: Motion.inOut);
        if (mounted) widget.onDone();
      }
    });
  }

  @override
  void dispose() {
    _ring.dispose();
    _fold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizeTransition(
      sizeFactor: _fold,
      axisAlignment: -1,
      child: FadeTransition(
        opacity: _fold,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(Gap.radiusL),
            border: Border.all(color: t.archived.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 38,
                child: AnimatedBuilder(
                  animation: _ring,
                  builder: (context, _) => Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: 1 - _ring.value,
                        strokeWidth: 3,
                        color: t.archived,
                        backgroundColor: t.sunken,
                      ),
                      Text('${(5 - _ring.value * 5).ceil()}',
                          style: context.text.labelMedium?.copyWith(color: t.ink)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('archiving_title'.t(context), style: context.text.titleSmall),
                    Text('archiving_hint'.t(context), style: context.text.bodySmall),
                  ],
                ),
              ),
              Pressable(
                onTap: () {
                  _ring.stop();
                  widget.onUndo();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(99)),
                  child: Text('undo'.t(context),
                      style: context.text.labelLarge?.copyWith(color: t.accent)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
