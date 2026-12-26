import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/chat_tab/chat_tab_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:chat_application/presentation/cubits/play_sound/play_sound_cubit.dart';
import 'package:chat_application/presentation/cubits/search/search_text_cubit.dart';
import 'package:chat_application/presentation/cubits/user_status/user_status_cubit.dart';
import 'package:chat_application/presentation/cubits/who_is_the_message/who_is_the_message_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../motion/entrance.dart';
import '../../motion/motion.dart';
import '../../motion/soft_route.dart';
import '../../session.dart';
import '../../theme/tokens.dart';
import '../../widgets/avatar.dart';
import '../../widgets/kit.dart';
import '../../widgets/states.dart';
import '../conversation/conversation_screen.dart';
import '../group/group_editor_screen.dart';
import 'account_sheet.dart';
import 'chat_tile.dart';

/// The list of chats: people and groups, with a gliding switch between them.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});

  final UserEntity user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _tabs = getItInstance<ChatTabCubit>();
  late final PageController _pages = PageController(initialPage: _tabs.state);
  final _search = TextEditingController();
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    Session.start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FetchChatCubit>().fetchChats(context: context);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    _search.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _tabs.changeTab(number: index);
    _pages.animateToPage(index, duration: Motion.gentle, curve: Motion.settle);
  }

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    if (!_searching) {
      _search.clear();
      context.read<SearchTextCubit>().onClearSearchBox();
    }
  }

  String _greeting(BuildContext context) {
    final h = DateTime.now().hour;
    if (h < 12) return 'good_morning'.t(context);
    if (h < 18) return 'good_afternoon'.t(context);
    return 'good_evening'.t(context);
  }

  Future<void> _refresh() =>
      context.read<FetchChatCubit>().fetchChats(context: context, silent: true);

  void _openChat({GroupEntity? group, PersonalEntity? personal}) {
    Navigator.of(context).push(SoftRoute(
      builder: (_) => ConversationScreen(
        user: widget.user,
        isGroup: group != null,
        group: group,
        personal: personal,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final firstName = (widget.user.name ?? '').split(' ').first;
    return BlocListener<WhoIsTheMessageCubit, String>(
      listener: (context, chatId) {
        if (chatId.isNotEmpty) {
          context.read<PlaySoundCubit>().playMessageSound(chatId: chatId);
        }
      },
      child: Scaffold(
        backgroundColor: t.canvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: FadeSlideIn(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${_greeting(context)}${context.isRtl ? '،' : ','} $firstName',
                                style: context.text.bodyMedium),
                            const SizedBox(height: 2),
                            Text('your_chats'.t(context), style: context.text.headlineMedium),
                          ],
                        ),
                      ),
                    ),
                    IconBtn(
                      icon: _searching ? Icons.close_rounded : Icons.search_rounded,
                      onTap: _toggleSearch,
                      tooltip: 'search_in_chats'.t(context),
                    ),
                    const SizedBox(width: 10),
                    IconBtn(
                      icon: Icons.group_add_rounded,
                      tooltip: 'create_a_group'.t(context),
                      onTap: () => Navigator.of(context).push(SoftRoute(
                        builder: (_) => GroupEditorScreen(user: widget.user),
                      )),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => showAccountSheet(context, widget.user),
                      child: Hero(
                        tag: 'me-avatar',
                        child: Avatar(
                          seed: widget.user.id ?? '',
                          name: widget.user.name,
                          url: widget.user.image,
                          size: 44,
                          ring: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SoftSize(
                child: _searching
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: FadeSlideIn(
                          offset: const Offset(0, -8),
                          child: SoftField(
                            controller: _search,
                            hint: 'search_in_chats'.t(context),
                            icon: Icons.search_rounded,
                            autofocus: true,
                            onChanged: context.read<SearchTextCubit>().onSearchTextChanged,
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                child: BlocBuilder<FetchChatCubit, FetchChatState>(
                  builder: (context, state) {
                    var people = 0, groups = 0;
                    if (state is FetchChatSuccessfully) {
                      for (final p in state.personals) {
                        people += p.newNotifications ?? 0;
                      }
                      for (final g in state.groups) {
                        groups += g.newNotifications ?? 0;
                      }
                    }
                    return BlocBuilder<ChatTabCubit, int>(
                      bloc: _tabs,
                      builder: (context, tab) => SegmentedTabs(
                        labels: ['individuals'.t(context), 'groups'.t(context)],
                        index: tab,
                        badges: [people, groups],
                        onChanged: _goTo,
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: BlocBuilder<FetchChatCubit, FetchChatState>(
                  builder: (context, state) {
                    if (state is FetchChatError) {
                      return ErrorState(
                        message: state.message,
                        retryLabel: 'retry'.t(context),
                        onRetry: () => context.read<FetchChatCubit>().fetchChats(context: context),
                      );
                    }
                    if (state is! FetchChatSuccessfully) {
                      return const SkeletonList();
                    }
                    return PageView(
                      controller: _pages,
                      onPageChanged: (i) => _tabs.changeTab(number: i),
                      children: [
                        _ChatList(
                          key: const PageStorageKey('people'),
                          personals: state.personals,
                          onRefresh: _refresh,
                          onOpenPersonal: (p) => _openChat(personal: p),
                        ),
                        _ChatList(
                          key: const PageStorageKey('groups'),
                          groups: state.groups,
                          onRefresh: _refresh,
                          onOpenGroup: (g) => _openChat(group: g),
                          onCreateGroup: () => Navigator.of(context).push(SoftRoute(
                            builder: (_) => GroupEditorScreen(user: widget.user),
                          )),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatList extends StatelessWidget {
  const _ChatList({
    super.key,
    this.personals,
    this.groups,
    required this.onRefresh,
    this.onOpenPersonal,
    this.onOpenGroup,
    this.onCreateGroup,
  });

  final List<PersonalEntity>? personals;
  final List<GroupEntity>? groups;
  final Future<void> Function() onRefresh;
  final ValueChanged<PersonalEntity>? onOpenPersonal;
  final ValueChanged<GroupEntity>? onOpenGroup;
  final VoidCallback? onCreateGroup;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return BlocBuilder<SearchTextCubit, String>(
      builder: (context, query) {
        final q = query.trim().toLowerCase();
        bool match(String? name) => q.isEmpty || (name ?? '').toLowerCase().contains(q);
        final people = (personals ?? []).where((p) => match(p.name)).toList();
        final rooms = (groups ?? []).where((g) => match(g.name)).toList();
        final isGroups = groups != null;
        final count = isGroups ? rooms.length : people.length;

        if (count == 0) {
          return EmptyState(
            title: q.isNotEmpty
                ? 'no_results'.t(context)
                : (isGroups ? 'no_groups_founded' : 'no_individuals_founded').t(context),
            message: q.isNotEmpty ? null : (isGroups ? 'no_groups_hint' : 'no_people_hint').t(context),
            action: isGroups && q.isEmpty ? 'create_a_group'.t(context) : null,
            onAction: onCreateGroup,
          );
        }
        return RefreshIndicator(
          color: t.accent,
          backgroundColor: t.surface,
          onRefresh: onRefresh,
          child: BlocBuilder<UserStatusCubit, List<String>>(
            builder: (context, online) => ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
              itemCount: count,
              itemBuilder: (context, i) {
                final Widget tile;
                if (isGroups) {
                  final g = rooms[i];
                  tile = ChatTile.group(group: g, onTap: () => onOpenGroup?.call(g));
                } else {
                  final p = people[i];
                  tile = ChatTile.personal(
                    personal: p,
                    online: online.contains(p.userDataEntity?.sId),
                    onTap: () => onOpenPersonal?.call(p),
                  );
                }
                return FadeSlideIn(
                  key: ValueKey(isGroups ? rooms[i].sId : people[i].sId),
                  delay: Motion.stagger(i),
                  child: tile,
                );
              },
            ),
          ),
        );
      },
    );
  }
}
