import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:chat_application/presentation/cubits/share_message/share_message_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../motion/entrance.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../motion/sheet.dart';
import '../../theme/tokens.dart';
import '../../widgets/avatar.dart';
import '../../widgets/kit.dart';

/// Pick a chat to share a discussion with.
Future<void> showShareSheet(BuildContext context,
        {required MessagesEntity message, required String currentChatId}) =>
    showSoftSheet(context,
        builder: (_) => _ShareSheet(message: message, currentChatId: currentChatId, host: context));

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.message, required this.currentChatId, required this.host});
  final MessagesEntity message;
  final String currentChatId;
  final BuildContext host;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  String _q = '';
  String? _sending;

  Future<void> _share({GroupEntity? group, PersonalEntity? personal}) async {
    final id = group?.sId ?? personal?.sId;
    setState(() => _sending = id);
    final cubit = getItInstance<ShareMessageCubit>();
    await cubit.shareMessage(
      context: widget.host,
      isGroup: group != null,
      group: group ?? GroupEntity(),
      personal: personal ?? PersonalEntity(),
      messages: widget.message,
      file: widget.message.fileEntity,
    );
    await cubit.close();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final chats = getItInstance<FetchChatCubit>();
    bool match(String? n) => _q.isEmpty || (n ?? '').toLowerCase().contains(_q);
    final groups = chats.groups.where((g) => g.sId != widget.currentChatId && match(g.name)).toList();
    final people =
        chats.personals.where((p) => p.sId != widget.currentChatId && match(p.name)).toList();
    final rows = <Widget>[
      if (groups.isNotEmpty) SectionLabel('groups'.t(context)),
      for (final g in groups)
        _ShareRow(
          seed: g.sId ?? '',
          name: g.name ?? '',
          logo: g.logo,
          isGroup: true,
          busy: _sending == g.sId,
          onTap: _sending == null ? () => _share(group: g) : null,
        ),
      if (people.isNotEmpty) SectionLabel('individuals'.t(context)),
      for (final p in people)
        _ShareRow(
          seed: p.userDataEntity?.sId ?? '',
          name: p.name ?? '',
          logo: p.logo,
          isGroup: false,
          busy: _sending == p.sId,
          onTap: _sending == null ? () => _share(personal: p) : null,
        ),
    ];
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('share_discussion'.t(context), style: context.text.titleLarge),
            const SizedBox(height: 4),
            Text(
              (widget.message.content ?? widget.message.fileEntity?.name ?? '').replaceAll('\n', ' '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: 14),
            SoftField(
              hint: 'search_in_chats'.t(context),
              icon: Icons.search_rounded,
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 20),
                itemCount: rows.length,
                itemBuilder: (context, i) => FadeSlideIn(
                  delay: Motion.stagger(i, stepMs: 30),
                  offset: const Offset(0, 10),
                  child: rows[i],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.seed,
    required this.name,
    required this.logo,
    required this.isGroup,
    required this.busy,
    this.onTap,
  });
  final String seed;
  final String name;
  final String? logo;
  final bool isGroup;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Avatar(seed: seed, name: name, url: logo, isGroup: isGroup, size: 42),
            const SizedBox(width: 12),
            Expanded(child: Text(name, style: context.text.titleSmall)),
            AnimatedSwitcher(
              duration: Motion.short,
              child: busy
                  ? SizedBox(
                      key: const ValueKey('b'),
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: t.accent))
                  : Container(
                      key: const ValueKey('s'),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(99)),
                      child: Text('send'.t(context),
                          style: context.text.labelMedium?.copyWith(color: t.accent, fontWeight: FontWeight.w600)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
