import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../../common/utilities/attachment_store.dart';
import '../../../common/utilities/choose_file_from_phone.dart';
import '../../motion/entrance.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme/tokens.dart';
import '../../widgets/file_tile.dart';

typedef ComposerSend = Future<bool> Function(String text, PickedAttachment? file);

/// The floating writing bar: attach, write, emoji and a send button that
/// blooms in when there is something to send.
class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.hint,
    required this.onSend,
    this.allowAttach = true,
    this.autofocus = false,
    this.compact = false,
    this.disabledNote,
  });

  final String hint;
  final ComposerSend onSend;
  final bool allowAttach;
  final bool autofocus;
  final bool compact;

  /// When set, the bar is replaced by this calm note.
  final String? disabledNote;

  @override
  State<Composer> createState() => ComposerState();
}

class ComposerState extends State<Composer> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  PickedAttachment? _file;
  bool _emoji = false;
  bool _sending = false;

  bool get _canSend => (_text.text.trim().isNotEmpty || _file != null) && !_sending;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    _focus.addListener(() {
      if (_focus.hasFocus && _emoji) setState(() => _emoji = false);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void focus() => _focus.requestFocus();

  Future<void> _attach() async {
    final file = await chooseFileFromPhone();
    if (file != null && mounted) setState(() => _file = file);
  }

  Future<void> _send() async {
    if (!_canSend) return;
    setState(() => _sending = true);
    final ok = await widget.onSend(_text.text.trim(), _file);
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (ok) {
        _text.clear();
        _file = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (widget.disabledNote != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.closed.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(Gap.radiusM),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_rounded, size: 18, color: t.closed),
            const SizedBox(width: 10),
            Expanded(child: Text(widget.disabledNote!, style: context.text.bodyMedium)),
          ],
        ),
      );
    }
    final radius = widget.compact ? 22.0 : 26.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SoftSize(
          duration: Motion.base,
          child: _file == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FadeSlideIn(
                    offset: const Offset(0, 10),
                    child: _AttachmentPreview(
                      file: _file!,
                      onRemove: () => setState(() => _file = null),
                    ),
                  ),
                ),
        ),
        AnimatedContainer(
          duration: Motion.base,
          curve: Motion.settle,
          padding: EdgeInsets.all(widget.compact ? 4 : 6),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: _focus.hasFocus ? t.accent.withValues(alpha: 0.4) : t.line),
            boxShadow: widget.compact ? null : t.liftShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (widget.allowAttach)
                _RoundIcon(
                  icon: Icons.add_rounded,
                  onTap: _attach,
                  tooltip: 'attach'.t(context),
                ),
              _RoundIcon(
                icon: _emoji ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined,
                onTap: () {
                  setState(() => _emoji = !_emoji);
                  if (_emoji) {
                    _focus.unfocus();
                  } else {
                    _focus.requestFocus();
                  }
                },
                tooltip: 'emoji'.t(context),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    minLines: 1,
                    maxLines: 5,
                    textInputAction: TextInputAction.newline,
                    style: context.text.bodyLarge,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      hintText: widget.hint,
                      hintStyle: context.text.bodyLarge?.copyWith(color: t.inkFaint),
                    ),
                  ),
                ),
              ),
              _SendButton(enabled: _canSend, busy: _sending, onTap: _send),
            ],
          ),
        ),
        SoftSize(
          duration: Motion.gentle,
          child: _emoji
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Gap.radiusL),
                    child: EmojiPicker(
                      textEditingController: _text,
                      config: Config(
                        height: 260,
                        locale: Localizations.localeOf(context),
                        checkPlatformCompatibility: true,
                        emojiViewConfig: EmojiViewConfig(
                          backgroundColor: t.surface,
                          columns: 8,
                          emojiSizeMax: 26,
                        ),
                        categoryViewConfig: CategoryViewConfig(
                          backgroundColor: t.surface,
                          indicatorColor: t.accent,
                          iconColorSelected: t.accent,
                          iconColor: t.inkFaint,
                        ),
                        bottomActionBarConfig: const BottomActionBarConfig(enabled: false),
                        searchViewConfig: SearchViewConfig(backgroundColor: t.surface),
                      ),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.onTap, this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.86,
      semanticLabel: tooltip,
      child: SizedBox(
        width: 42,
        height: 42,
        child: AnimatedSwitcher(
          duration: Motion.short,
          transitionBuilder: (c, a) => RotationTransition(
            turns: Tween(begin: 0.85, end: 1.0).animate(a),
            child: FadeTransition(opacity: a, child: c),
          ),
          child: Icon(icon, key: ValueKey(icon), color: t.inkSoft, size: 24),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.enabled, required this.busy, required this.onTap});
  final bool enabled;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final rtl = context.isRtl;
    return Pressable(
      onTap: enabled ? onTap : null,
      pressedScale: 0.86,
      semanticLabel: 'send'.t(context),
      child: AnimatedContainer(
        duration: Motion.gentle,
        curve: Motion.settle,
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          gradient: enabled || busy ? t.thread : null,
          color: enabled || busy ? null : t.sunken,
          shape: BoxShape.circle,
          boxShadow: enabled
              ? [BoxShadow(color: t.accent.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 6))]
              : null,
        ),
        child: AnimatedScale(
          duration: Motion.gentle,
          curve: enabled ? Curves.easeOutBack : Motion.settle,
          scale: enabled || busy ? 1 : 0.82,
          child: busy
              ? Padding(
                  padding: const EdgeInsets.all(12),
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: t.onAccent),
                )
              : Transform.flip(
                  flipX: rtl,
                  child: Icon(Icons.arrow_upward_rounded,
                      color: enabled ? t.onAccent : t.inkFaint, size: 22),
                ),
        ),
      ),
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({required this.file, required this.onRemove});
  final PickedAttachment file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bytes = AttachmentStore.get(file.path);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(Gap.radiusM),
        boxShadow: t.softShadow,
      ),
      child: Row(
        children: [
          if (file.isImage && bytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(bytes, width: 46, height: 46, fit: BoxFit.cover),
            )
          else
            Builder(builder: (context) {
              final look = fileLook(file.extension, t);
              return Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: look.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(look.icon, color: look.color),
              );
            }),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
                Text(readableSize('${file.size}'), style: context.text.bodySmall),
              ],
            ),
          ),
          Pressable(
            onTap: onRemove,
            pressedScale: 0.85,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.close_rounded, color: t.inkFaint, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
