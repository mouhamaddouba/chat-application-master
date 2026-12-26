import 'package:material_ui/material_ui.dart';

import '../motion/breathing.dart';
import '../motion/entrance.dart';
import '../theme/tokens.dart';
import 'brand_mark.dart';
import 'kit.dart';

/// A calm empty state: the woven mark on a soft disc, a title and a hint.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.onAction,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: FadeSlideIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: t.accentSoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: icon == null
                    ? const BrandMark(size: 58)
                    : Icon(icon, size: 46, color: t.accent),
              ),
              const SizedBox(height: 22),
              Text(title, textAlign: TextAlign.center, style: context.text.titleLarge),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(message!, textAlign: TextAlign.center, style: context.text.bodyMedium),
              ],
              if (action != null) ...[
                const SizedBox(height: 22),
                SoftButton(label: action!, onTap: onAction, expand: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Grey rounded placeholders that breathe while a list loads.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 6, this.tall = false});
  final int count;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(color: t.sunken, borderRadius: BorderRadius.circular(8)),
        );
    return Breathing(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: count,
        itemBuilder: (context, i) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          height: tall ? 168 : 78,
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(tall ? Gap.radiusL : Gap.radiusM),
          ),
          child: Row(
            crossAxisAlignment: tall ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: t.sunken, shape: BoxShape.circle),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: tall ? MainAxisAlignment.start : MainAxisAlignment.center,
                  children: [
                    bar(120 + (i % 3) * 30.0, 12),
                    const SizedBox(height: 10),
                    bar(200 - (i % 2) * 50.0, 10),
                    if (tall) ...[
                      const SizedBox(height: 10),
                      bar(double.infinity, 10),
                      const SizedBox(height: 10),
                      bar(160, 10),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An error with a retry button.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, this.onRetry, this.retryLabel});
  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) => EmptyState(
        icon: Icons.cloud_off_rounded,
        title: message,
        action: onRetry == null ? null : retryLabel,
        onAction: onRetry,
      );
}

/// A centred, calm confirm dialog. Returns true when confirmed.
Future<bool> showSoftConfirm(
  BuildContext context, {
  required String title,
  String? message,
  required String confirm,
  required String cancel,
  bool danger = false,
  IconData icon = Icons.help_outline_rounded,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: cancel,
    barrierColor: Colors.black.withValues(alpha: 0.3),
    transitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (context, _, _) {
      final t = context.tokens;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Material(
            color: t.surface,
            borderRadius: BorderRadius.circular(Gap.radiusXL),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: (danger ? t.danger : t.accent).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: danger ? t.danger : t.accent),
                  ),
                  const SizedBox(height: 16),
                  Text(title, textAlign: TextAlign.center, style: context.text.titleLarge),
                  if (message != null) ...[
                    const SizedBox(height: 8),
                    Text(message, textAlign: TextAlign.center, style: context.text.bodyMedium),
                  ],
                  const SizedBox(height: 22),
                  SoftButton(
                    label: confirm,
                    tone: danger ? SoftButtonTone.danger : SoftButtonTone.primary,
                    onTap: () => Navigator.pop(context, true),
                  ),
                  const SizedBox(height: 8),
                  SoftButton(
                    label: cancel,
                    tone: SoftButtonTone.quiet,
                    onTap: () => Navigator.pop(context, false),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, a, _, child) {
      final c = CurvedAnimation(parent: a, curve: const Cubic(0.16, 1, 0.3, 1));
      return FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(c), child: child),
      );
    },
  );
  return result ?? false;
}
