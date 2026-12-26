import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../motion/entrance.dart';
import '../../motion/motion.dart';
import '../../theme/tokens.dart';
import '../../widgets/kit.dart';
import '../../widgets/states.dart';
import '../conversation/composer.dart';
import '../conversation/discussion_card.dart';
import '../conversation/discussion_controller.dart';

/// A discussion with all of its replies, and a bar to reply.
class DiscussionScreen extends StatelessWidget {
  const DiscussionScreen({super.key, required this.scope, required this.discussionId});

  final ChatScope scope;
  final String discussionId;

  MessagesEntity? _find(FetchMessagesState state) {
    if (state is! FetchMessagesSuccessfully) return null;
    for (final m in state.messages) {
      if (m.sId == discussionId) return m;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final actions = scope.actions(context);
    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<FetchMessagesCubit, FetchMessagesState>(
          bloc: getItInstance<FetchMessagesCubit>(),
          builder: (context, state) {
            final m = _find(state);
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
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
                            Text('replies_screen'.t(context), style: context.text.titleLarge),
                            if (m != null)
                              Text(
                                'replies_count'.t(context).replaceFirst('{n}', '${m.replyList.length}'),
                                style: context.text.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: m == null
                      ? EmptyState(title: 'discussion_gone'.t(context), icon: Icons.inventory_2_outlined)
                      : ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                          children: [
                            FadeSlideIn(
                              child: DiscussionCard(
                                message: m,
                                myId: scope.myId,
                                actions: actions,
                                showReplies: false,
                              ),
                            ),
                            if (m.replyList.isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 30),
                                child: Text('no_replies_yet'.t(context),
                                    textAlign: TextAlign.center, style: context.text.bodyMedium),
                              )
                            else
                              Padding(
                                padding: const EdgeInsetsDirectional.only(start: 6, top: 6),
                                child: Column(
                                  children: [
                                    for (var i = 0; i < m.replyList.length; i++)
                                      FadeSlideIn(
                                        key: ValueKey(m.replyList[i].sId ?? i),
                                        delay: Motion.stagger(i, stepMs: 40),
                                        child: ReplyTile(
                                          reply: m.replyList[i],
                                          myId: scope.myId,
                                          threadColor: t.statusColor(m.status),
                                          last: i == m.replyList.length - 1,
                                          onOpenImage: actions.onOpenImage,
                                          onOpenFile: actions.onOpenFile,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                if (m != null)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                      child: SoftSwitcher(
                        child: Composer(
                          key: ValueKey(m.status),
                          hint: 'write_a_replay'.t(context),
                          disabledNote: m.status == 'open' || m.status == null
                              ? null
                              : 'close_discussion_msg'.t(context),
                          onSend: (text, file) => scope.sendReply(context, m, text, file),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
