import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/common/constants/menu_items.dart';
import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/menu_item.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/chat_tab/chat_tab_cubit.dart';
import 'package:chat_application/presentation/cubits/current_screen/current_screen_cubit.dart';
import 'package:chat_application/presentation/cubits/discussion_repalies/discussion_repalies_cubit.dart';
import 'package:chat_application/presentation/cubits/edit_discussion/edit_discussion_cubit.dart';
import 'package:chat_application/presentation/cubits/emoji/emoji_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/remove_new_notifications/remove_new_notifications_cubit.dart';
import 'package:chat_application/presentation/cubits/user_status/user_status_cubit.dart';
import 'package:chat_application/presentation/cubits/view_send_box/view_discussion_box_cubit.dart';
import 'package:chat_application/presentation/layouts/custom_error_layou.dart';
import 'package:chat_application/presentation/layouts/custom_loading_layout.dart';
import 'package:chat_application/presentation/screens/conversation/widget/discussion_list_item_widget.dart';
import 'package:chat_application/presentation/screens/conversation/widget/write_discussion_widget.dart';
import 'package:chat_application/presentation/screens/create_group/create_group_screen.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../cubits/archive_discussion/archive_discussion_cubit.dart';
import '../../cubits/play_sound/play_sound_cubit.dart';
import '../../cubits/search/search_text_cubit.dart';
import '../../cubits/who_is_the_message/who_is_the_message_cubit.dart';
import '../../layouts/search_box_layout.dart';
import '../archive/archive_screen.dart';

class ConversationScreen extends StatefulWidget {
  final UserEntity user;
  final PersonalEntity? personal;
  final GroupEntity? group;
  final bool isGroup;
  final String? name;
  final String? image;
  const ConversationScreen(
      {Key? key,
      required this.user,
      this.name,
      this.image,
      this.personal,
      this.group,
      required this.isGroup})
      : super(key: key);

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  late ArchiveDiscussionCubit archiveCubit;
  late SendBoxCubit sendBoxCubit;
  late FetchMessagesCubit fetchMessagesCubit;
  late PlaySoundCubit playSoundCubit;
  late WhoIsTheMessageCubit whoIsTheMessageCubit;
  late RemoveNewNotificationsCubit removeNewNotificationsCubit;
  late CurrentScreenCubit currentScreenCubit;
  bool isSearchFocused = false;
  List<MenuItem> menuItems = [];
  TextEditingController replayController = TextEditingController();
  TextEditingController searchTextEditingController = TextEditingController();

  removeNotification() {
    removeNewNotificationsCubit.removeNotification(
      chatId:
          widget.isGroup ? widget.group?.sId ?? '' : widget.personal?.sId ?? '',
      context: context,
    );
  }

  fetchChatMessages() {
    fetchMessagesCubit.fetchMessage(
      context: context,
      chatId:
          widget.isGroup ? widget.group?.sId ?? '' : widget.personal?.sId ?? '',
      limit: 20,
      offset: 0,
    );
  }

  @override
  void initState() {
    archiveCubit = BlocProvider.of<ArchiveDiscussionCubit>(context);
    currentScreenCubit = getItInstance<CurrentScreenCubit>();
    currentScreenCubit.enterConversationScreen(
        chatId:
            (widget.isGroup ? widget.group?.sId : widget.personal?.sId) ?? '');
    archiveCubit.clearArchiveDiscussion();
    sendBoxCubit = getItInstance<SendBoxCubit>();
    sendBoxCubit.hideSendBox();
    whoIsTheMessageCubit = getItInstance<WhoIsTheMessageCubit>();
    playSoundCubit = getItInstance<PlaySoundCubit>();
    fetchMessagesCubit = getItInstance<FetchMessagesCubit>();
    fetchChatMessages();
    removeNewNotificationsCubit = getItInstance<RemoveNewNotificationsCubit>();
    removeNotification();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final emojiCubit = getItInstance<EmojiCubit>();
    final searchCubit = BlocProvider.of<SearchTextCubit>(context);

    PopupMenuItem<MenuItem> buildItem(MenuItem item) {
      return PopupMenuItem(
        value: item,
        child: Row(
          children: [
            Icon(
              item.icon,
              color: Colors.grey.shade700,
            ),
            const SizedBox(width: 12),
            Text(item.text, style: const TextStyle(fontSize: 14)),
          ],
        ),
      );
    }

    appBarWidget() {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: BlocBuilder<ChatTabCubit, int>(
          builder: (context, tabNumber) {
            menuItems.clear();
            if (tabNumber == 0) {
              menuItems.add(MenuItems.items[1]);
              menuItems.add(MenuItems.items[2]);
            } else {
              menuItems.add(MenuItems.items[0]);
              menuItems.add(MenuItems.items[1]);
              menuItems.add(MenuItems.items[2]);
            }
            return Row(
              children: [
                GestureDetector(
                  onTap: () {
                    emojiCubit.closeEmoji();
                    removeNotification();
                    currentScreenCubit.closeConversationScreen();
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 10.w),
                        width: 50.w,
                        height: 50.h,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: CachedNetworkImage(
                            imageUrl: widget.image ?? '',
                            placeholder: (context, url) => const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(
                                color: AppColors.cornflowerBlue,
                                strokeWidth: 1,
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: AppColors.screenBackgroundColor,
                              child: const Icon(
                                Icons.person,
                                color: AppColors.hintTextColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white),
                            ),
                            BlocBuilder<UserStatusCubit, List<String>>(
                              builder: (context, onlineMembers) {
                                return onlineMembers.contains(
                                        widget.personal?.userDataEntity?.sId)
                                    ? Text(
                                        'online',
                                        style: TextStyle(
                                            fontSize: 16.sp,
                                            color: AppColors.onlineColor),
                                      )
                                    : const SizedBox();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                    onTap: () {
                      setState(() {
                        isSearchFocused = !isSearchFocused;
                        searchTextEditingController.text = '';
                        // searchCubit.onClearSearchBox();
                      });
                      searchCubit.onClearSearchBox();
                    },
                    child: isSearchFocused
                        ? Icon(
                            Icons.close,
                            size: 28.sp,
                            color: Colors.white,
                          )
                        : SvgPicture.asset(
                            'assets/svgs/search.svg',
                            color: Colors.white,
                            width: 28.w,
                            height: 28.h,
                          )),
                GestureDetector(
                  child: Padding(
                    padding: EdgeInsets.only(left: 23.w, right: 5.w),
                    child: PopupMenuButton<MenuItem>(
                        color: Colors.white,
                        child: const Icon(
                          Icons.more_vert,
                          color: Colors.white,
                          size: 30,
                        ),
                        onSelected: (result) {
                          if (result.id == 1) {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => CreateGroupScreen(
                                          user: widget.user,
                                          group: widget.group,
                                          isCrateGroup: false,
                                        )));
                          } else if (result.id == 2) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ArchiveScreen(
                                  user: widget.user,
                                  isGroup: widget.isGroup,
                                  group: widget.group,
                                  personal: widget.personal,
                                ),
                              ),
                            );
                          } else if (result.id == 3) {}
                        },
                        itemBuilder: (context) => [
                              ...menuItems.map(buildItem).toList(),
                            ]),
                  ),
                ),
              ],
            );
          },
        ),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getItInstance<SendBoxCubit>(),
        ),
        BlocProvider(
          create: (context) => getItInstance<DiscussionRepliesCubit>(),
        ),
        BlocProvider(
          create: (context) => getItInstance<EditDiscussionCubit>(),
        ),
      ],
      child: BlocBuilder<EmojiCubit, TextEditingController?>(
        builder: (context, controller) {
          return WillPopScope(
            onWillPop: () async {
              if (controller != null) {
                emojiCubit.closeEmoji();
                return false;
              } else {
                currentScreenCubit.closeConversationScreen();
                removeNotification();
                return true;
              }
            },
            child: SafeArea(
              child: BlocBuilder<SearchTextCubit, String>(
                builder: (context, searchText) {
                  return Scaffold(
                    backgroundColor: AppColors.screenBackgroundColor,
                    appBar: PreferredSize(
                      preferredSize:
                          Size.fromHeight(isSearchFocused ? 130.h : 70.h),
                      child: Container(
                        color: AppColors.cornflowerBlue,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            appBarWidget(),
                            isSearchFocused
                                ? SearchBoxLayout(
                                    margin: const EdgeInsets.only(
                                        top: 10, left: 16, right: 16),
                                    hint: TranslationConstants.searchInChat
                                        .t(context),
                                    onChange: (String value) {
                                      searchCubit.onSearchTextChanged(
                                          value.toLowerCase());
                                    },
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      ),
                    ),
                    body: GestureDetector(
                      onTap: () {
                        emojiCubit.closeEmoji();
                        sendBoxCubit.hideSendBox();
                      },
                      child: Stack(
                        children: [
                          Image.asset(
                            'assets/images/app_background.png',
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                          Column(
                            children: [
                              BlocBuilder<FetchMessagesCubit,
                                  FetchMessagesState>(
                                builder: (context, messagesState) {
                                  if (messagesState is FetchMessagesLoading) {
                                    return const Expanded(
                                        child: CustomLoadingLayout());
                                  }
                                  if (messagesState is FetchMessagesError) {
                                    return CustomErrorLayout(
                                        message: messagesState.message);
                                  }
                                  if (messagesState
                                      is FetchMessagesSuccessfully) {
                                    return Expanded(
                                      child: ListView.builder(
                                        reverse: true,
                                        padding: EdgeInsets.only(
                                            top: 20.h,
                                            bottom: 120.h,
                                            left: 6,
                                            right: 6),
                                        itemCount:
                                            messagesState.messages.length,
                                        itemBuilder: (context, index) {
                                          return (searchText.isEmpty ||
                                                  messagesState
                                                      .messages[index].content!
                                                      .toLowerCase()
                                                      .contains(searchText
                                                          .toLowerCase()))
                                              ? messagesState.messages[index]
                                                          .status !=
                                                      "archive"
                                                  ? DiscussionListItemWidget(
                                                      user: widget.user,
                                                      isGroup: widget.isGroup,
                                                      group: widget.group ??
                                                          GroupEntity(),
                                                      personal:
                                                          widget.personal ??
                                                              PersonalEntity(),
                                                      archiveCubit:
                                                          archiveCubit,
                                                      message: messagesState
                                                          .messages[index],
                                                    )
                                                  : const SizedBox()
                                              : const SizedBox();
                                        },
                                      ),
                                    );
                                  }
                                  return const SizedBox();
                                },
                              ),
                            ],
                          ),
                          Positioned(
                            bottom: 0,
                            child: WriteDiscussionWidget(
                              personal: widget.personal ?? PersonalEntity(),
                              group: widget.group ?? GroupEntity(),
                              isGroup: widget.isGroup,
                              chatId: widget.isGroup
                                  ? widget.group?.sId ?? ''
                                  : widget.personal?.sId ?? '',
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
