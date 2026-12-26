import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/presentation/cubits/change_status/change_status_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_archive_messages/fetch_archive_messages_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../../common/utilities/convert_date_to_readable_format.dart';
import '../../motion/entrance.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme/tokens.dart';
import '../../widgets/avatar.dart';
import '../../widgets/kit.dart';
import '../../widgets/states.dart';
import '../conversation/discussion_controller.dart';

/// Archived discussions of a chat, each with a Restore button.
class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key, required this.scope});
  final ChatScope scope;

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final _cubit = getItInstance<FetchArchiveMessagesCubit>();
  final _restoring = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cubit.fetchArchiveMessages(context: context, chatId: widget.scope.chatId, limit: 50, offset: 0);
      }
    });
  }

  void _restore(String id) {
    setState(() => _restoring.add(id));
    getItInstance<ChangeStatusCubit>().changeStatus(
      context: context,
      isGroup: widget.scope.isGroup,
      group: widget.scope.g,
      personal: widget.scope.p,
      status: 'close',
      discussionId: id,
    );
    // The chat will refetch its list next time it opens; remove here now.
    _cubit.removeMessage(messageId: id);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final locale = Localizations.localeOf(context).languageCode;
    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  IconBtn(
                    icon: context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                    onTap: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('archived_discussion'.t(context), style: context.text.titleLarge),
                        Text('archived_hint'.t(context), style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<FetchArchiveMessagesCubit, FetchArchiveMessagesState>(
                bloc: _cubit,
                builder: (context, state) {
                  if (state is FetchArchivedMessagesError) {
                    return ErrorState(message: state.message);
                  }
                  if (state is! FetchArchivedMessagesSuccessfully) {
                    return const SkeletonList(count: 4);
                  }
                  final items = state.archivedMessages;
                  if (items.isEmpty) {
                    return EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'archive_empty'.t(context),
                      message: 'archive_empty_hint'.t(context),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final m = items[i];
                      final busy = _restoring.contains(m.sId);
                      return FadeSlideIn(
                        key: ValueKey(m.sId),
                        delay: Motion.stagger(i),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: t.surface,
                            borderRadius: BorderRadius.circular(Gap.radiusL),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Avatar(
                                  seed: m.senderEntity?.sId ?? '',
                                  name: m.senderEntity?.name,
                                  url: m.senderEntity?.img,
                                  size: 38),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${m.senderEntity?.name ?? ''} · ${friendlyTime(m.createdDate, locale, yesterday: 'yesterday'.t(context))}',
                                      style: context.text.labelMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      (m.content ?? '').isNotEmpty ? m.content! : (m.fileEntity?.name ?? ''),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.text.bodyLarge,
                                    ),
                                    const SizedBox(height: 10),
                                    Pressable(
                                      onTap: busy ? null : () => _restore(m.sId ?? ''),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                        decoration: BoxDecoration(
                                          color: t.accentSoft,
                                          borderRadius: BorderRadius.circular(99),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.unarchive_rounded, size: 17, color: t.accent),
                                            const SizedBox(width: 6),
                                            Text('re_store'.t(context),
                                                style: context.text.labelMedium
                                                    ?.copyWith(color: t.accent, fontWeight: FontWeight.w600)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
