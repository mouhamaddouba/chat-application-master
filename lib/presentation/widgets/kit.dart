import 'package:material_ui/material_ui.dart';

import '../motion/entrance.dart';
import '../motion/motion.dart';
import '../motion/pressable.dart';
import '../theme/tokens.dart';

/// The main call to action: a full-width pill with the brand gradient.
class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    this.onTap,
    this.loading = false,
    this.icon,
    this.tone = SoftButtonTone.primary,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final IconData? icon;
  final SoftButtonTone tone;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = onTap != null && !loading;
    final primary = tone == SoftButtonTone.primary;
    final danger = tone == SoftButtonTone.danger;
    final fg = primary
        ? t.onAccent
        : danger
            ? t.danger
            : t.ink;
    return Pressable(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        duration: Motion.base,
        opacity: enabled || loading ? 1 : 0.45,
        child: AnimatedContainer(
          duration: Motion.base,
          curve: Motion.settle,
          height: 54,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            gradient: primary ? t.thread : null,
            color: primary
                ? null
                : danger
                    ? t.danger.withValues(alpha: 0.10)
                    : t.sunken,
            borderRadius: BorderRadius.circular(99),
            boxShadow: primary && enabled
                ? [BoxShadow(color: t.accent.withValues(alpha: 0.32), blurRadius: 22, offset: const Offset(0, 10))]
                : null,
          ),
          child: Center(
            child: SoftSwitcher(
              child: loading
                  ? SizedBox(
                      key: const ValueKey('l'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
                    )
                  : Row(
                      key: ValueKey(label),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: fg, size: 20),
                          const SizedBox(width: 8),
                        ],
                        Text(label, style: context.text.labelLarge?.copyWith(color: fg)),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

enum SoftButtonTone { primary, quiet, danger }

/// A round icon button with a soft surface.
class IconBtn extends StatelessWidget {
  const IconBtn({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 44,
    this.filled = true,
    this.color,
    this.tooltip,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final bool filled;
  final Color? color;
  final String? tooltip;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.9,
      semanticLabel: tooltip,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: filled ? t.surface : Colors.transparent,
          shape: BoxShape.circle,
          boxShadow: filled ? [BoxShadow(color: t.shadow, blurRadius: 14, offset: const Offset(0, 5))] : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: size * 0.48, color: color ?? t.ink),
            if (badge)
              PositionedDirectional(
                top: size * 0.22,
                end: size * 0.22,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: t.like, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A text field on a soft sunken surface, with a leading icon.
class SoftField extends StatefulWidget {
  const SoftField({
    super.key,
    this.controller,
    required this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.autofocus = false,
    this.errorText,
    this.trailing,
    this.focusNode,
  });

  final TextEditingController? controller;
  final String hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final int? minLines;
  final bool autofocus;
  final String? errorText;
  final Widget? trailing;
  final FocusNode? focusNode;

  @override
  State<SoftField> createState() => _SoftFieldState();
}

class _SoftFieldState extends State<SoftField> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  bool _hidden = true;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final focused = _focus.hasFocus;
    final error = widget.errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: Motion.base,
          curve: Motion.settle,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: focused ? t.surface : t.sunken,
            borderRadius: BorderRadius.circular(Gap.radiusM),
            border: Border.all(
              color: error
                  ? t.danger
                  : focused
                      ? t.accent.withValues(alpha: 0.55)
                      : Colors.transparent,
              width: 1.4,
            ),
            boxShadow: focused
                ? [BoxShadow(color: t.accent.withValues(alpha: 0.10), blurRadius: 18, offset: const Offset(0, 6))]
                : null,
          ),
          child: Row(
            crossAxisAlignment:
                (widget.maxLines ?? 2) > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Padding(
                  padding: EdgeInsets.only(top: (widget.maxLines ?? 2) > 1 ? 16 : 0),
                  child: AnimatedSwitcher(
                    duration: Motion.short,
                    child: Icon(widget.icon,
                        key: ValueKey(focused),
                        size: 21,
                        color: focused ? t.accent : t.inkFaint),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  obscureText: widget.obscure && _hidden,
                  keyboardType: widget.keyboardType,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  textInputAction: widget.textInputAction,
                  maxLines: widget.obscure ? 1 : widget.maxLines,
                  minLines: widget.minLines,
                  autofocus: widget.autofocus,
                  style: context.text.bodyLarge,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 17),
                    border: InputBorder.none,
                    hintText: widget.hint,
                    hintStyle: context.text.bodyLarge?.copyWith(color: t.inkFaint),
                  ),
                ),
              ),
              if (widget.obscure)
                Pressable(
                  onTap: () => setState(() => _hidden = !_hidden),
                  pressedScale: 0.85,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: AnimatedSwitcher(
                      duration: Motion.short,
                      transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                      child: Icon(
                        _hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        key: ValueKey(_hidden),
                        size: 20,
                        color: t.inkFaint,
                      ),
                    ),
                  ),
                ),
              ?widget.trailing,
            ],
          ),
        ),
        SoftSize(
          duration: Motion.base,
          child: error
              ? Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14, top: 6),
                  child: Text(widget.errorText!,
                      style: context.text.bodySmall?.copyWith(color: t.danger)),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// Open / closed / archived, as a small coloured pill.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, required this.label});
  final String? status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens.statusColor(status);
    return AnimatedContainer(
      duration: Motion.base,
      curve: Motion.settle,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: Motion.base,
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          SoftSwitcher(
            duration: Motion.short,
            child: Text(label,
                key: ValueKey(label),
                style: context.text.labelSmall?.copyWith(color: c, letterSpacing: 0)),
          ),
        ],
      ),
    );
  }
}

/// Unread count; pops when it changes and hides at zero.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, this.muted = false});
  final int count;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AnimatedScale(
      scale: count > 0 ? 1 : 0,
      duration: Motion.base,
      curve: count > 0 ? Curves.easeOutBack : Curves.easeInCubic,
      child: SpringPop(
        trigger: count,
        amount: 0.22,
        child: Container(
          constraints: const BoxConstraints(minWidth: 22),
          height: 22,
          padding: const EdgeInsets.symmetric(horizontal: 7),
          decoration: BoxDecoration(
            gradient: muted ? null : t.thread,
            color: muted ? t.sunken : null,
            borderRadius: BorderRadius.circular(99),
          ),
          alignment: Alignment.center,
          child: Text(
            count > 99 ? '99+' : '$count',
            style: context.text.labelSmall?.copyWith(
              color: muted ? t.inkSoft : t.onAccent,
              fontSize: 11.5,
              letterSpacing: 0,
            ),
          ),
        ),
      ),
    );
  }
}

/// Two or more segments with a pill that glides to the selected one.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.badges = const [],
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final List<int> badges;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.sunken,
        borderRadius: BorderRadius.circular(99),
      ),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth / labels.length;
        return Stack(
          children: [
            AnimatedPositionedDirectional(
              duration: Motion.gentle,
              curve: Motion.settle,
              start: w * index,
              top: 0,
              bottom: 0,
              width: w,
              child: Container(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: [BoxShadow(color: t.shadow, blurRadius: 12, offset: const Offset(0, 4))],
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: Pressable(
                      onTap: () => onChanged(i),
                      pressedScale: 0.95,
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedDefaultTextStyle(
                              duration: Motion.base,
                              curve: Motion.settle,
                              style: context.text.labelLarge!.copyWith(
                                color: i == index ? t.ink : t.inkSoft,
                                fontWeight: i == index ? FontWeight.w600 : FontWeight.w500,
                              ),
                              child: Text(labels[i]),
                            ),
                            if (i < badges.length && badges[i] > 0) ...[
                              const SizedBox(width: 6),
                              CountBadge(count: badges[i], muted: i != index),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

/// A quiet label above a group of rows.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(6, 18, 6, 10),
        child: Row(
          children: [
            Expanded(
              child: Text(text,
                  style: context.text.labelMedium?.copyWith(
                      color: context.tokens.inkFaint, fontWeight: FontWeight.w600)),
            ),
            ?trailing,
          ],
        ),
      );
}

/// A white rounded panel.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(Gap.l)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(Gap.radiusL),
        boxShadow: t.softShadow,
      ),
      child: child,
    );
  }
}

/// A tappable settings-style row.
class SoftRow extends StatelessWidget {
  const SoftRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = color ?? t.accent;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: c, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleSmall),
                  if (subtitle != null)
                    Text(subtitle!, style: context.text.bodySmall),
                ],
              ),
            ),
            trailing ??
                (onTap == null
                    ? const SizedBox()
                    : Icon(
                        context.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                        color: t.inkFaint)),
          ],
        ),
      ),
    );
  }
}
