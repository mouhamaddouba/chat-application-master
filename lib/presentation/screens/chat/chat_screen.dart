import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/chat_tab/chat_tab_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:chat_application/presentation/cubits/search/search_text_cubit.dart';
import 'package:chat_application/presentation/cubits/share_discussion_group/share_discussion_group_cubit.dart';
import 'package:chat_application/presentation/cubits/share_message/share_message_cubit.dart';
import 'package:chat_application/presentation/layouts/custom_error_layou.dart';
import 'package:chat_application/presentation/layouts/custom_loading_layout.dart';
import 'package:chat_application/presentation/screens/chat/chat_tabs_widget.dart';
import 'package:chat_application/presentation/screens/drawer/navigation_drawer.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:just_audio/just_audio.dart';
import '../../../main.dart';
import '../../cubits/font/font_cubit.dart';
import '../../cubits/get_user_data/get_user_data_cubit.dart';
import '../../cubits/play_sound/play_sound_cubit.dart';
import '../../cubits/who_is_the_message/who_is_the_message_cubit.dart';
import '../../layouts/search_box_layout.dart';
import 'group_tab_widget/groups_screen.dart';
import 'individual_tab_widget/personal_screen.dart';

class ChatScreen extends StatefulWidget {
  final bool isSharedScreen;
  final MessagesEntity? sharedMessage;
  final UserEntity user;

  const ChatScreen(
      {Key? key,
      required this.user,
      this.isSharedScreen = false,
      this.sharedMessage})
      : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  bool isSearchFocused = false;
  TextEditingController searchTextEditingController = TextEditingController();
  TextStyle styleChatHome = const TextStyle(color: Colors.white, fontSize: 24);
  TextStyle styleShareDisc = const TextStyle(color: Colors.white, fontSize: 20);
  late FetchChatCubit fetchChatCubit;
  final playSoundCubit = getItInstance<PlaySoundCubit>();
  late AudioPlayer player;
  @override
  void initState() {
    fetchChatCubit = getItInstance<FetchChatCubit>()
      ..fetchChats(context: context);
    player = AudioPlayer();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final searchCubit = BlocProvider.of<SearchTextCubit>(context);
    final scaffoldKey = GlobalKey<ScaffoldState>();

    appBarWidget() {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          children: [
            GestureDetector(
              child: widget.isSharedScreen
                  ? SvgPicture.asset(
                      'assets/svgs/arraw_back.svg',
                      color: Colors.white,
                      width: 26.25.w,
                      height: 23.09.h,
                    )
                  : SvgPicture.asset(
                      'assets/svgs/menu.svg',
                      color: Colors.white,
                      width: 32.w,
                      height: 32.h,
                    ),
              onTap: () {
                if (widget.isSharedScreen == true) {
                  Navigator.pop(context);
                } else {
                  scaffoldKey.currentState!.openDrawer();
                }
              },
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                widget.isSharedScreen ? 'Share Discussion' : 'TeleworkPro',
                style: widget.isSharedScreen ? styleShareDisc : styleChatHome,
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  isSearchFocused = !isSearchFocused;
                  searchTextEditingController.text = '';
                  //searchCubit.onClearSearchBox();
                });
              },
              child: isSearchFocused
                  ? const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    )
                  : Padding(
                      padding: EdgeInsets.only(right: 15.w),
                      child: SvgPicture.asset(
                        'assets/svgs/search.svg',
                        color: Colors.white,
                        width: 24.w,
                        height: 23.17.h,
                      ),
                    ),
            ),
          ],
        ),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getItInstance<ShareDiscussionGroupCubit>(),
        ),
        // ..fetchChats(context: context)

        BlocProvider(
          create: (context) => getItInstance<GetUserDataCubit>()
            ..fetchUserData(context: context),
        ),
        BlocProvider(
          create: (context) => getItInstance<ShareMessageCubit>(),
        ),
      ],
      child: SafeArea(
        child: BlocBuilder<SearchTextCubit, String>(
          builder: (context, searchText) {
            return BlocBuilder<GetUserDataCubit, GetUserDataState>(
              builder: (context, userDatastate) {
                if (userDatastate is GetUserDataStateLoading) {
                  return const CustomLoadingLayout();
                }
                if (userDatastate is GetUserDataStateError) {
                  return CustomErrorLayout(message: userDatastate.message);
                }
                if (userDatastate is GetUserDataStateSuccessfully) {
                  return BlocListener<WhoIsTheMessageCubit, String>(
                    listener: (messageContext, messageOwner) {
                      if (messageOwner != '') {
                        playSoundCubit.playMessageSound(
                            chatId: messageOwner, context: context);
                      }
                    },
                    child: BlocBuilder<FontCubit, double>(
                      builder: (context, fontSize) {
                        ;
                        return Scaffold(
                          key: scaffoldKey,
                          drawer: NavigationDrawer(
                            userData: userDatastate.userData,
                          ),
                          backgroundColor: AppColors.screenBackgroundColor,
                          appBar: PreferredSize(
                            preferredSize: Size.fromHeight(isSearchFocused
                                ? (175)
                                : (fontSize == 1.4 ? 120 : 110)),
                            child: Container(
                              padding: const EdgeInsets.only(top: 12),
                              color: AppColors.cornflowerBlue,
                              child: Column(
                                children: [
                                  appBarWidget(),
                                  isSearchFocused
                                      ? SearchBoxLayout(
                                          margin: const EdgeInsets.only(
                                              top: 16, left: 16, right: 16),
                                          hint: TranslationConstants
                                              .searchInChat
                                              .t(context),
                                          onChange: (value) {
                                            searchCubit
                                                .onSearchTextChanged(value);
                                          },
                                        )
                                      : const SizedBox(
                                          height: 0,
                                        ),
                                  const Spacer(),
                                  const ChatTabsWidget(),
                                ],
                              ),
                            ),
                          ),
                          body: BlocBuilder<FetchChatCubit, FetchChatState>(
                            builder: (context, chatsState) {
                              if (chatsState is FetchChatLoading) {
                                return const CustomLoadingLayout();
                              }
                              if (chatsState is FetchChatError) {
                                return CustomErrorLayout(
                                    message: chatsState.message);
                              }
                              if (chatsState is FetchChatSuccessfully) {
                                return Column(
                                  children: [
                                    Expanded(
                                      child: BlocBuilder<ChatTabCubit, int>(
                                        builder: (context, tabNumber) {
                                          return tabNumber == 0
                                              ? PersonalsScreen(
                                                  fontSize: fontSize,
                                                  user: widget.user,
                                                  message: widget.sharedMessage,
                                                  isShareScreen:
                                                      widget.isSharedScreen,
                                                  personalsList:
                                                      chatsState.personals,
                                                )
                                              : GroupsScreen(
                                                  fontSize: fontSize,
                                                  user: widget.user,
                                                  message: widget.sharedMessage,
                                                  isShareScreen:
                                                      widget.isSharedScreen,
                                                  groupList: chatsState.groups,
                                                );
                                        },
                                      ),
                                    ),
                                    // widget.isSharedScreen
                                    //     ? BlocBuilder<ShareDiscussionGroupCubit,
                                    //         List<String>>(
                                    //         builder: (context, members) {
                                    //           return SelectMemberButton(
                                    //               onTab: () {
                                    //                 if (members.isNotEmpty) {
                                    //                   //TODO: write code to share message
                                    //
                                    //                 }
                                    //               },
                                    //               isActive:
                                    //                   members.isEmpty ? false : true);
                                    //         },
                                    //       )
                                    //     : const SizedBox(),
                                  ],
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                        );
                      },
                    ),
                  );
                }
                return const SizedBox();
              },
            );
          },
        ),
      ),
    );
  }
}
