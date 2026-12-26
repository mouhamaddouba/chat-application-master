// ignore_for_file: avoid_print
import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/change_status/change_status_cubit.dart';
import 'package:chat_application/presentation/cubits/like_message/like_message_cubit.dart';
import 'package:chat_application/presentation/screens/chat/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import '../../../cubits/archive_discussion/archive_discussion_cubit.dart';
import 'discussion_item_button_widget.dart';

class DiscussionItemButtonsBarWidget extends StatefulWidget {
  final UserEntity user;
  final bool isClose;
  final String messageId;
  final bool isGroup;
  final GroupEntity? group;
  final PersonalEntity? personal;
  final MessagesEntity? message;
  final ArchiveDiscussionCubit archiveCubit;

  const DiscussionItemButtonsBarWidget(
      {Key? key,
      required this.user,
      required this.isClose,
      required this.messageId,
      required this.isGroup,
      this.group,
      this.message,
      this.personal,
      required this.archiveCubit})
      : super(key: key);

  @override
  State<DiscussionItemButtonsBarWidget> createState() =>
      _DiscussionItemButtonsBarWidgetState();
}

class _DiscussionItemButtonsBarWidgetState
    extends State<DiscussionItemButtonsBarWidget> {
  late LikeMessageCubit likeMessageCubit;
  late ChangeStatusCubit changeStatusCubit;
  bool isLikeByMe = false;
late AudioPlayer player;
  @override
  void initState() {
    likeMessageCubit = getItInstance<LikeMessageCubit>();
    changeStatusCubit = getItInstance<ChangeStatusCubit>();
   player = AudioPlayer();
    if ((widget.message?.likesList.contains(widget.user.id)) ?? false) {
      setState(() {
        isLikeByMe = true;
      });
    }

    super.initState();
  }

@override
void dispose() {
  player.dispose();
  super.dispose();
}
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => likeMessageCubit,
        ),
        BlocProvider(
          create: (context) => changeStatusCubit,
        ),
      ],
      child: Column(
        children: [
          const Divider(thickness: 0.5, height: 0),
          Container(
            height: 35,
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: widget.isClose
                ? Row(
                    children: [
                      DiscussionItemButtonWidget(
                          onTab: () {
                            changeStatusCubit.changeStatus(
                              context: context,
                              isGroup: widget.isGroup,
                              group: widget.group,
                              personal: widget.personal,
                              status: 'open',
                              discussionId: widget.messageId,
                            );
                          },
                          title: TranslationConstants.reOpen.t(context),
                          icon: 'assets/svgs/reopen_icon.svg'),
                      DiscussionItemButtonWidget(
                          onTab: () async{
                             await player.setAsset('assets/sounds/archive_disc.mp3');
                              player.play();
                            widget.archiveCubit.archive(id: widget.messageId);
                          },
                          title: TranslationConstants.archive.t(context),
                          icon: 'assets/svgs/archive_dis_icon.svg'),
                    ],
                  )
                : Row(
                    children: [
                      DiscussionItemButtonWidget(
                          onTab: () async {
                            likeMessageCubit.addLikeToMessage(
                              userId: widget.user.id ?? '',
                              context: context,
                              isGroup: widget.isGroup,
                              group: widget.group ?? GroupEntity(),
                              personal: widget.personal ?? PersonalEntity(),
                              type: isLikeByMe ? 'dislike' : 'like',
                              discussionId: widget.messageId,
                            );
                            setState(() {
                              isLikeByMe = !isLikeByMe;
                            });
                            await player.setAsset('assets/sounds/like_disc.mp3');
                          isLikeByMe? player.play():player.stop();
                          },
                          isClicked: isLikeByMe,
                          title: isLikeByMe
                              ? TranslationConstants.dislike.t(context)
                              : TranslationConstants.like.t(context),
                          icon: 'assets/svgs/like_icon.svg'),
                      DiscussionItemButtonWidget(
                          onTab: ()async {
                            changeStatusCubit.changeStatus(
                              context: context,
                              isGroup: widget.isGroup,
                              group: widget.group,
                              personal: widget.personal,
                              status: 'close',
                              discussionId: widget.messageId,
                            );
                             await player.setAsset('assets/sounds/close_disc.mp3');
                            player.play();
                          },
                          title: TranslationConstants.close.t(context),
                          icon: 'assets/svgs/password.svg'),
                      DiscussionItemButtonWidget(
                          onTab: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(
                                  user: widget.user,
                                  isSharedScreen: true,
                                  sharedMessage: widget.message,
                                ),
                              ),
                            );
                          },
                          title: TranslationConstants.share.t(context),
                          icon: 'assets/svgs/share_icon.svg'),
                    ],
                  ),
          ),
          const Divider(thickness: 0.5, height: 0),
        ],
      ),
    );
  }
}
