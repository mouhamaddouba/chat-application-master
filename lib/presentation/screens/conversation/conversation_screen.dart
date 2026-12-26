import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/archive_discussion/archive_discussion_cubit.dart';
import 'package:chat_application/presentation/cubits/change_status/change_status_cubit.dart';
import 'package:chat_application/presentation/cubits/current_screen/current_screen_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/remove_new_notifications/remove_new_notifications_cubit.dart';
import 'package:chat_application/presentation/cubits/user_status/user_status_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../../common/utilities/app_keys.dart';
import '../../motion/entrance.dart';
import '../../motion/motion.dart';
import '../../motion/sheet.dart';
import '../../motion/soft_route.dart';
import '../../theme/tokens.dart';
import '../../widgets/avatar.dart';
import '../../widgets/kit.dart';
import '../../widgets/states.dart';
import '../archive/archive_screen.dart';
import '../group/group_editor_screen.dart';
import 'archive_pending_card.dart';
import 'composer.dart';
import 'discussion_card.dart';
import 'discussion_controller.dart';

/// One chat: its discussions, newest at the bottom, and a writing bar.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.user,
    required this.isGroup,
    this.personal,
    this.group,
  });

  final UserEntity user;
  final PersonalEntity? personal;
  final GroupEntity? group;
  final bool isGroup;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  late final ChatScope scope = ChatScope(
    user: widget.user,
    isGroup: widget.isGroup,
    group: widget.group,
    personal: widget.personal,
  );
  final _archive = ArchiveDiscussionCubit();
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _seen = <String>{};
  bool _searching = false;
  String _query = '';
  bool _firstLoad = true;

  late final FetchMessagesCubit _messages = getItInstance<FetchMessagesCubit>();
  late final CurrentScreenCubit _current = getItInstance<CurrentScreenCubit>();

  @override
  void initState() {
    super.initState();
    _current.enterConversationScreen(chatId: scope.chatId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _messages.fetchMessage(context: context, chatId: scope.chatId, limit: 30, offset: 0);
      getItInstance<RemoveNewNotificationsCubit>()
          .removeNotification(chatId: scope.chatId, context: context);
    });
  }

  @override
  void dispose() {
    _current.closeConversationScreen();
    _messages.leaveChat();
    final appContext = appNavigatorKey.currentContext;
    if (appContext != null) {
      getItInstance<RemoveNewNotificationsCubit>()
          .removeNotification(chatId: scope.chatId, context: appContext);
    }
    _archive.close();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  GroupEntity? get _liveGroup {
    if (!widget.isGroup) return null;
    final groups = getItInstance<FetchChatCubit>().groups;
    for (final g in groups) {
      if (g.sId == widget.group?.sId) return g;
    }
    return widget.group;
  }

  void _scrollToNewest() {
    if (_scroll.hasClients) {
      _scroll.animateTo(0, duration: Motion.gentle, curve: Motion.settle);
    }
  }

  Future<void> _menu() async {
    final t = context.tokens;
    await showSoftSheet(
      context,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.isGroup)
              SoftRow(
                icon: Icons.edit_rounded,
                title: 'edit_group'.t(sheet),
                subtitle: 'edit_group_hint'.t(sheet),
                onTap: () {
                  Navigator.pop(sheet);
                  Navigator.of(context).push(SoftRoute(
                    builder: (_) => GroupEditorScreen(user: widget.user, group: _liveGroup),
                  ));
                },
              ),
            SoftRow(
              icon: Icons.inventory_2_outlined,
              title: 'archived_discussion'.t(sheet),
              subtitle: 'archived_hint'.t(sheet),
              color: t.archived,
              onTap: () {
                Navigator.pop(sheet);
                Navigator.of(context).push(SoftRoute(builder: (_) => ArchiveScreen(scope: scope)));
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final name = widget.isGroup
        ? (_liveGroup?.name ?? '')
        : (widget.personal?.name ?? widget.personal?.userDataEntity?.name ?? '');
    return BlocProvider.value(
      value: _archive,
      child: Builder(builder: (context) {
        final actions = scope.actions(context);
        return Scaffold(
          backgroundColor: t.canvas,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _Header(
                  name: name,
                  scope: scope,
                  group: _liveGroup,
                  searching: _searching,
                  onBack: () => Navigator.maybePop(context),
                  onSearch: () => setState(() {
                    _searching = !_searching;
                    if (!_searching) {
                      _search.clear();
                      _query = '';
                    }
                  }),
                  onMenu: _menu,
                ),
                SoftSize(
                  child: _searching
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                          child: SoftField(
                            controller: _search,
                            hint: 'search_in_discussions'.t(context),
                            icon: Icons.search_rounded,
                            autofocus: true,
                            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      BlocConsumer<FetchMessagesCubit, FetchMessagesState>(
                        bloc: _messages,
                        listenWhen: (a, b) =>
                            a is FetchMessagesSuccessfully &&
                            b is FetchMessagesSuccessfully &&
                            b.messages.length > a.messages.length,
                        listener: (_, _) => _scrollToNewest(),
                        builder: (context, state) {
                          if (state is FetchMessagesError) {
                            return ErrorState(
                              message: state.message,
                              retryLabel: 'retry'.t(context),
                              onRetry: () => _messages.fetchMessage(
                                  context: context, chatId: scope.chatId, limit: 30, offset: 0),
                            );
                          }
                          if (state is! FetchMessagesSuccessfully) {
                            return const SkeletonList(count: 3, tall: true);
                          }
                          return _list(context, state.messages, actions);
                        },
                      ),
                      PositionedDirectional(
                        start: 12,
                        end: 12,
                        bottom: 0,
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Composer(
                              hint: 'write_your_discussion'.t(context),
                              onSend: (text, file) => scope.sendDiscussion(context, text, file),
                            ),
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
      }),
    );
  }

  Widget _list(BuildContext context, List<MessagesEntity> all, DiscussionActions actions) {
    final visible = all
        .where((m) => m.status != 'archive')
        .where((m) => _query.isEmpty || (m.content ?? '').toLowerCase().contains(_query))
        .toList();
    final animateAll = _firstLoad;
    if (_firstLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _firstLoad = false);
    }

    if (visible.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 90),
        child: EmptyState(
          title: _query.isNotEmpty ? 'no_results'.t(context) : 'no_discussions'.t(context),
          message: _query.isNotEmpty ? null : 'no_discussions_hint'.t(context),
        ),
      );
    }
    return BlocBuilder<ArchiveDiscussionCubit, List<String>>(
      builder: (context, pending) => ListView.builder(
        controller: _scroll,
        reverse: true,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 120),
        itemCount: visible.length,
        itemBuilder: (context, i) {
          final m = visible[i];
          final id = m.sId ?? 'p$i';
          final isNew = !_seen.contains(id);
          _seen.add(id);
          final Widget card = pending.contains(m.sId)
              ? ArchivePendingCard(
                  key: ValueKey('arch-$id'),
                  onUndo: () => context.read<ArchiveDiscussionCubit>().undo(id: id),
                  onDone: () {
                    getItInstance<ChangeStatusCubit>().changeStatus(
                      context: context,
                      isGroup: scope.isGroup,
                      group: scope.g,
                      personal: scope.p,
                      status: 'archive',
                      discussionId: id,
                    );
                    context.read<ArchiveDiscussionCubit>().undo(id: id);
                  },
                )
              : DiscussionCard(
                  key: ValueKey('card-$id'),
                  message: m,
                  myId: scope.myId,
                  actions: actions,
                );
          if (!isNew) return card;
          return FadeSlideIn(
            key: ValueKey('in-$id'),
            delay: animateAll ? Motion.stagger(i, stepMs: 60, max: 5) : Duration.zero,
            offset: const Offset(0, 22),
            child: card,
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.scope,
    required this.group,
    required this.searching,
    required this.onBack,
    required this.onSearch,
    required this.onMenu,
  });

  final String name;
  final ChatScope scope;
  final GroupEntity? group;
  final bool searching;
  final VoidCallback onBack;
  final VoidCallback onSearch;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final personal = scope.personal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          IconBtn(
            icon: context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
            onTap: onBack,
            tooltip: 'back'.t(context),
          ),
          const SizedBox(width: 12),
          BlocBuilder<UserStatusCubit, List<String>>(
            builder: (context, online) {
              final isOnline = !scope.isGroup && online.contains(personal?.userDataEntity?.sId);
              return Avatar(
                seed: scope.isGroup ? (group?.sId ?? '') : (personal?.userDataEntity?.sId ?? ''),
                name: name,
                url: scope.isGroup ? group?.logo : personal?.logo,
                isGroup: scope.isGroup,
                online: scope.isGroup ? null : isOnline,
                size: 42,
              );
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
                BlocBuilder<UserStatusCubit, List<String>>(
                  builder: (context, online) {
                    String sub;
                    Color color = t.inkFaint;
                    if (scope.isGroup) {
                      final members = group?.membersIds ?? const [];
                      final here = members.where(online.contains).length;
                      sub = 'members_count'.t(context).replaceFirst('{n}', '${members.length}');
                      if (here > 0) {
                        sub += ' · ${'online_count'.t(context).replaceFirst('{n}', '$here')}';
                      }
                    } else if (online.contains(personal?.userDataEntity?.sId)) {
                      sub = 'online'.t(context);
                      color = t.online;
                    } else {
                      sub = personal?.description?.isNotEmpty == true
                          ? personal!.description!
                          : 'offline'.t(context);
                    }
                    return SoftSwitcher(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(sub,
                          key: ValueKey(sub),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(color: color)),
                    );
                  },
                ),
              ],
            ),
          ),
          IconBtn(
            icon: searching ? Icons.close_rounded : Icons.search_rounded,
            filled: false,
            onTap: onSearch,
            tooltip: 'search_in_discussions'.t(context),
          ),
          IconBtn(
            icon: Icons.more_vert_rounded,
            filled: false,
            onTap: onMenu,
            tooltip: 'more'.t(context),
          ),
        ],
      ),
    );
  }
}
