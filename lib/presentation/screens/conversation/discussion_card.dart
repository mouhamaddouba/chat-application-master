import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/replay_entity.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../../common/utilities/convert_date_to_readable_format.dart';
import '../../../common/utilities/parst_html_text_span.dart';
import '../../motion/entrance.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme/tokens.dart';
import '../../widgets/avatar.dart';
import '../../widgets/file_tile.dart';
import '../../widgets/kit.dart';
import '../../widgets/net_image.dart';
import 'composer.dart';

/// Everything a card can ask its screen to do.
class DiscussionActions {
  const DiscussionActions({
    required this.onLike,
    required this.onShare,
    required this.onStatus,
    required this.onArchive,
    required this.onEdit,
    required this.onOpenThread,
    required this.onOpenImage,
    required this.onOpenFile,
    required this.onReply,
  });

  final void Function(MessagesEntity m, bool like) onLike;
  final void Function(MessagesEntity m) onShare;
  final void Function(MessagesEntity m, String status) onStatus;
  final void Function(MessagesEntity m) onArchive;
  final void Function(MessagesEntity m) onEdit;
  final void Function(MessagesEntity m) onOpenThread;
  final void Function(String url, String heroTag, String? name) onOpenImage;
  final void Function(FileEntity file) onOpenFile;
  final ComposerSend Function(MessagesEntity m) onReply;
}

String statusLabel(BuildContext context, String? status) => switch (status) {
  'close' => 'status_closed'.t(context),
  'archive' => 'status_archived'.t(context),
  _ => 'status_open'.t(context),
};

/// A discussion: who started it, what it says, its status, likes and the
/// replies hanging from a thread in the status colour.
class DiscussionCard extends StatefulWidget {
  const DiscussionCard({
    super.key,
    required this.message,
    required this.myId,
    required this.actions,
    this.inlineReplies = 2,
    this.showReplies = true,
    this.interactive = true,
  });

  final MessagesEntity message;
  final String myId;
  final DiscussionActions actions;
  final int inlineReplies;
  final bool showReplies;
  final bool interactive;

  @override
  State<DiscussionCard> createState() => _DiscussionCardState();
}

class _DiscussionCardState extends State<DiscussionCard> {
  bool _replying = false;
  final _composer = GlobalKey<ComposerState>();

  MessagesEntity get m => widget.message;
  bool get _mine => m.senderEntity?.sId == widget.myId;
  bool get _liked => m.likesList.contains(widget.myId);
  bool get _open => (m.status ?? 'open') == 'open';

  void _toggleReply() {
    setState(() => _replying = !_replying);
    if (_replying) {
      Future<void>.delayed(Motion.short, () => _composer.currentState?.focus());
    }
  }

  Future<void> _more() async {
    final t = context.tokens;
    final items = <(IconData, String, Color?, VoidCallback)>[
      if (_mine && _open)
        (
          Icons.edit_rounded,
          'edit'.t(context),
          null,
          () => widget.actions.onEdit(m),
        ),
      (
        Icons.ios_share_rounded,
        'share'.t(context),
        null,
        () => widget.actions.onShare(m),
      ),
      if (_open)
        (
          Icons.lock_outline_rounded,
          'close_discussion'.t(context),
          t.closed,
          () => widget.actions.onStatus(m, 'close'),
        )
      else
        (
          Icons.lock_open_rounded,
          're_open'.t(context),
          t.open,
          () => widget.actions.onStatus(m, 'open'),
        ),
      (
        Icons.inventory_2_outlined,
        'archive'.t(context),
        t.archived,
        () => widget.actions.onArchive(m),
      ),
    ];
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 460),
        reverseDuration: Duration(milliseconds: 280),
        curve: Motion.settle,
      ),
      builder: (context) => Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(Gap.radiusXL),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++)
                FadeSlideIn(
                  delay: Motion.stagger(i, stepMs: 35),
                  offset: const Offset(0, 10),
                  child: SoftRow(
                    icon: items[i].$1,
                    title: items[i].$2,
                    color: items[i].$3,
                    trailing: const SizedBox(),
                    onTap: () => Navigator.pop(context, i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) items[picked].$4();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final locale = Localizations.localeOf(context).languageCode;
    final status = m.status ?? 'open';
    final statusColor = t.statusColor(status);
    final replies = m.replyList;
    final shown = widget.showReplies
        ? replies.sublist(
            (replies.length - widget.inlineReplies).clamp(0, replies.length),
          )
        : <ReplayEntity>[];
    final name = _mine ? 'you'.t(context) : (m.senderEntity?.name ?? '');
    final pending = m.sId == null || m.sId == '-1';

    return Pressable(
      onLongPress: widget.interactive ? _more : null,
      pressedScale: 0.99,
      haptic: false,
      child: AnimatedContainer(
        duration: Motion.gentle,
        curve: Motion.settle,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(Gap.radiusL),
          boxShadow: t.softShadow,
        ),
        child: Stack(
          children: [
            // the thread
            PositionedDirectional(
              start: 0,
              top: 22,
              bottom: 22,
              child: AnimatedContainer(
                duration: Motion.gentle,
                curve: Motion.settle,
                width: 3.5,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: const BorderRadiusDirectional.horizontal(
                    end: Radius.circular(4),
                  ).resolve(Directionality.of(context)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Avatar(
                        seed: m.senderEntity?.sId ?? '',
                        name: m.senderEntity?.name,
                        url: m.senderEntity?.img,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: context.text.titleSmall),
                            Text(
                              pending
                                  ? 'sending'.t(context)
                                  : friendlyTime(
                                      m.createdDate,
                                      locale,
                                      yesterday: 'yesterday'.t(context),
                                    ),
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      StatusChip(
                        status: status,
                        label: statusLabel(context, status),
                      ),
                      if (widget.interactive) ...[
                        const SizedBox(width: 4),
                        Pressable(
                          onTap: _more,
                          pressedScale: 0.85,
                          semanticLabel: 'more'.t(context),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              Icons.more_horiz_rounded,
                              color: t.inkFaint,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if ((m.content ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _RichContent(
                      text: m.content!,
                      style: context.text.bodyLarge!,
                    ),
                  ],
                  if (m.fileEntity?.url != null &&
                      m.fileEntity!.url!.isNotEmpty &&
                      m.fileEntity!.url != 'null') ...[
                    const SizedBox(height: 12),
                    _Attachment(
                      file: m.fileEntity!,
                      isImage: m.contentType == 'image',
                      heroTag: 'img-${m.sId}',
                      actions: widget.actions,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _LikeButton(
                        liked: _liked,
                        count: m.likesList.length,
                        onTap: widget.interactive && !pending
                            ? () => widget.actions.onLike(m, !_liked)
                            : null,
                      ),
                      const SizedBox(width: 6),
                      _ActionPill(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: replies.isEmpty
                            ? 'replay'.t(context)
                            : '${replies.length}',
                        active: _replying,
                        onTap: widget.interactive && _open && !pending
                            ? _toggleReply
                            : null,
                      ),
                      if (_open) ...[
                        const SizedBox(width: 6),
                        _ActionPill(
                          icon: Icons.ios_share_rounded,
                          label: '',
                          onTap: widget.interactive && !pending
                              ? () => widget.actions.onShare(m)
                              : null,
                        ),
                      ],
                      const SizedBox(width: 6),
                      if (widget.interactive && !pending)
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: SoftSwitcher(
                                child: _open
                                    ? _ActionPill(
                                        key: const ValueKey('close'),
                                        icon: Icons.lock_outline_rounded,
                                        label: 'close'.t(context),
                                        color: t.closed,
                                        onTap: () =>
                                            widget.actions.onStatus(m, 'close'),
                                      )
                                    : Row(
                                        key: const ValueKey('closed'),
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _ActionPill(
                                            icon: Icons.lock_open_rounded,
                                            label: 're_open'.t(context),
                                            color: t.open,
                                            onTap: () => widget.actions
                                                .onStatus(m, 'open'),
                                          ),
                                          const SizedBox(width: 6),
                                          _ActionPill(
                                            icon: Icons.inventory_2_outlined,
                                            label: '',
                                            color: t.archived,
                                            onTap: () =>
                                                widget.actions.onArchive(m),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (shown.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Divider(height: 1, color: t.line),
                    const SizedBox(height: 10),
                    for (var i = 0; i < shown.length; i++)
                      ReplyTile(
                        key: ValueKey(shown[i].sId ?? '${m.sId}-$i'),
                        reply: shown[i],
                        myId: widget.myId,
                        threadColor: statusColor,
                        last: i == shown.length - 1,
                        onOpenImage: widget.actions.onOpenImage,
                        onOpenFile: widget.actions.onOpenFile,
                      ),
                    if (replies.length > shown.length)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 40,
                          top: 2,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Pressable(
                            onTap: () => widget.actions.onOpenThread(m),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                'view_all_replies'
                                    .t(context)
                                    .replaceFirst('{n}', '${replies.length}'),
                                style: context.text.labelMedium?.copyWith(
                                  color: t.accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                  SoftSize(
                    child: _replying && _open
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Composer(
                              key: _composer,
                              compact: true,
                              hint: 'write_a_replay'.t(context),
                              onSend: (text, file) async {
                                final ok = await widget.actions.onReply(m)(
                                  text,
                                  file,
                                );
                                if (ok && mounted)
                                  setState(() => _replying = false);
                                return ok;
                              },
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                  if (!_open && status == 'close' && widget.showReplies) ...[
                    const SizedBox(height: 10),
                    Text(
                      'close_discussion_msg'.t(context),
                      style: context.text.bodySmall?.copyWith(color: t.closed),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Text with mentions highlighted and the right direction per paragraph.
class _RichContent extends StatelessWidget {
  const _RichContent({required this.text, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final spans = parseHtmlTextSpan(text, style.fontSize ?? 15);
    final plain = spans.map((s) => s.text ?? '').join();
    return Text.rich(
      TextSpan(
        children: [
          for (final s in spans)
            TextSpan(
              text: s.text,
              style: s.style?.color != null
                  ? TextStyle(
                      color: context.tokens.accent,
                      fontWeight: FontWeight.w600,
                    )
                  : null,
            ),
        ],
      ),
      textDirection: isRTL(plain) ? TextDirection.rtl : TextDirection.ltr,
      style: style,
    );
  }
}

class _Attachment extends StatelessWidget {
  const _Attachment({
    required this.file,
    required this.isImage,
    required this.heroTag,
    required this.actions,
  });
  final FileEntity file;
  final bool isImage;
  final String heroTag;
  final DiscussionActions actions;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (isImage && NetImage.canShow(file.url)) {
      return Pressable(
        onTap: () => actions.onOpenImage(file.url!, heroTag, file.name),
        pressedScale: 0.985,
        child: Hero(
          tag: heroTag,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Gap.radiusM),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: NetImage(
                url: file.url,
                fallback: Container(color: t.sunken),
              ),
            ),
          ),
        ),
      );
    }
    return FileTile(
      name: file.name ?? 'file',
      ext: file.ext,
      size: file.size,
      onTap: () => actions.onOpenFile(file),
    );
  }
}

/// One reply, hanging from the thread.
class ReplyTile extends StatelessWidget {
  const ReplyTile({
    super.key,
    required this.reply,
    required this.myId,
    required this.threadColor,
    required this.onOpenImage,
    required this.onOpenFile,
    this.last = false,
  });

  final ReplayEntity reply;
  final String myId;
  final Color threadColor;
  final bool last;
  final void Function(String url, String heroTag, String? name) onOpenImage;
  final void Function(FileEntity file) onOpenFile;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final locale = Localizations.localeOf(context).languageCode;
    final mine = reply.senderEntity?.sId == myId;
    final file = reply.fileEntity;
    final hasFile =
        file?.url != null && file!.url!.isNotEmpty && file.url != 'null';
    return FadeSlideIn(
      offset: const Offset(0, 8),
      duration: Motion.base,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 30,
              child: Column(
                children: [
                  Avatar(
                    seed: reply.senderEntity?.sId ?? '',
                    name: reply.senderEntity?.name,
                    url: reply.senderEntity?.img,
                    size: 28,
                  ),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: threadColor.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
                  decoration: BoxDecoration(
                    color: mine ? t.accentSoft : t.surfaceAlt,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              mine
                                  ? 'you'.t(context)
                                  : (reply.senderEntity?.name ?? ''),
                              style: context.text.labelMedium?.copyWith(
                                color: t.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            friendlyTime(
                              reply.createdDate,
                              locale,
                              yesterday: 'yesterday'.t(context),
                            ),
                            style: context.text.bodySmall?.copyWith(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      if ((reply.content ?? '').trim().isNotEmpty) ...[
                        const SizedBox(height: 3),
                        _RichContent(
                          text: reply.content!,
                          style: context.text.bodyMedium!.copyWith(
                            color: t.ink,
                          ),
                        ),
                      ],
                      if (hasFile) ...[
                        const SizedBox(height: 8),
                        reply.contentType == 'image' &&
                                NetImage.canShow(file.url)
                            ? Pressable(
                                onTap: () => onOpenImage(
                                  file.url!,
                                  'r-${reply.sId}',
                                  file.name,
                                ),
                                child: Hero(
                                  tag: 'r-${reply.sId}',
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: AspectRatio(
                                      aspectRatio: 16 / 10,
                                      child: NetImage(
                                        url: file.url,
                                        fallback: Container(color: t.sunken),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : FileTile(
                                dense: true,
                                name: file.name ?? 'file',
                                ext: file.ext,
                                size: file.size,
                                onTap: () => onOpenFile(file),
                              ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LikeButton extends StatelessWidget {
  const _LikeButton({required this.liked, required this.count, this.onTap});
  final bool liked;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = liked ? t.like : t.inkSoft;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.9,
      semanticLabel: 'like'.t(context),
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.settle,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: liked
              ? t.like.withValues(alpha: 0.10)
              : t.sunken.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SpringPop(
              trigger: liked,
              amount: 0.36,
              child: AnimatedSwitcher(
                duration: Motion.short,
                child: Icon(
                  liked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(liked),
                  size: 18,
                  color: c,
                ),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 5),
              _TickerText(
                '$count',
                style: context.text.labelMedium!.copyWith(color: c),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.color,
    this.active = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = color ?? (active ? t.accent : t.inkSoft);
    return Pressable(
      onTap: onTap,
      pressedScale: 0.9,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.settle,
        padding: EdgeInsets.symmetric(
          horizontal: label.isEmpty ? 8 : 11,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: color != null
              ? color!.withValues(alpha: 0.10)
              : active
              ? t.accentSoft
              : t.sunken.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: c),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 5),
              _TickerText(
                label,
                style: context.text.labelMedium!.copyWith(color: c),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A short text whose changes roll vertically, like a counter.
class _TickerText extends StatelessWidget {
  const _TickerText(this.text, {required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Motion.base,
    switchInCurve: Motion.settle,
    transitionBuilder: (child, a) => ClipRect(
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.6),
          end: Offset.zero,
        ).animate(a),
        child: FadeTransition(opacity: a, child: child),
      ),
    ),
    child: Text(text, key: ValueKey(text), style: style),
  );
}
