import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../../common/utilities/convert_date_to_readable_format.dart';
import '../../../common/utilities/parst_html_text_span.dart' show isRTL;
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme/tokens.dart';
import '../../widgets/avatar.dart';
import '../../widgets/kit.dart';

/// One chat in the list: avatar, name, the latest discussion and the time.
class ChatTile extends StatelessWidget {
  const ChatTile._({
    required this.id,
    required this.name,
    required this.logo,
    required this.isGroup,
    required this.unread,
    required this.last,
    required this.onTap,
    this.online,
    this.subtitleFallback,
  });

  factory ChatTile.group({required GroupEntity group, required VoidCallback onTap}) => ChatTile._(
        id: group.sId ?? '',
        name: group.name ?? '',
        logo: group.logo,
        isGroup: true,
        unread: group.newNotifications ?? 0,
        last: group.messageList.isEmpty ? null : group.messageList.last,
        onTap: onTap,
        subtitleFallback: group.description,
      );

  factory ChatTile.personal(
          {required PersonalEntity personal, required bool online, required VoidCallback onTap}) =>
      ChatTile._(
        id: personal.userDataEntity?.sId ?? personal.sId ?? '',
        name: personal.name ?? personal.userDataEntity?.name ?? '',
        logo: personal.logo,
        isGroup: false,
        unread: personal.newNotifications ?? 0,
        last: personal.messageList.isEmpty ? null : personal.messageList.last,
        onTap: onTap,
        online: online,
        subtitleFallback: personal.description,
      );

  final String id;
  final String name;
  final String? logo;
  final bool isGroup;
  final int unread;
  final MessagesEntity? last;
  final VoidCallback onTap;
  final bool? online;
  final String? subtitleFallback;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final locale = Localizations.localeOf(context).languageCode;
    final hasUnread = unread > 0;
    final m = last;
    final isFile = m != null && m.contentType != 'text' && m.fileEntity?.name != null &&
        (m.content ?? '').isEmpty;
    final preview = m == null
        ? (subtitleFallback ?? '')
        : isFile
            ? m.fileEntity!.name!
            : (m.content ?? '');
    final who = isGroup && m?.senderEntity?.name != null ? '${m!.senderEntity!.name}: ' : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.98,
        child: AnimatedContainer(
          duration: Motion.gentle,
          curve: Motion.settle,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(Gap.radiusL),
            border: Border.all(
              color: hasUnread ? t.accent.withValues(alpha: 0.28) : Colors.transparent,
            ),
            boxShadow: hasUnread ? t.softShadow : null,
          ),
          child: Row(
            children: [
              Avatar(seed: id, name: name, url: logo, isGroup: isGroup, online: online, size: 50),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            textDirection: isRTL(name) ? TextDirection.rtl : TextDirection.ltr,
                            textAlign: context.isRtl ? TextAlign.right : TextAlign.left,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          friendlyTime(m?.createdDate, locale, yesterday: 'yesterday'.t(context)),
                          style: context.text.labelSmall?.copyWith(
                            color: hasUnread ? t.accent : t.inkFaint,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (isFile) ...[
                          Icon(
                            m.contentType == 'image' ? Icons.image_rounded : Icons.attach_file_rounded,
                            size: 15,
                            color: t.inkFaint,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text.rich(
                            TextSpan(children: [
                              if (who.isNotEmpty)
                                TextSpan(
                                    text: who,
                                    style: TextStyle(color: t.ink, fontWeight: FontWeight.w500)),
                              TextSpan(text: preview.replaceAll('\n', ' ')),
                            ]),
                            textDirection: isRTL('$who$preview') ? TextDirection.rtl : TextDirection.ltr,
                            textAlign: context.isRtl ? TextAlign.right : TextAlign.left,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium?.copyWith(
                              color: hasUnread ? t.ink : t.inkSoft,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CountBadge(count: unread),
                      ],
                    ),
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
