import 'package:auto_direction/auto_direction.dart';
import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/presentation/cubits/discussion_repalies/discussion_repalies_cubit.dart';
import 'package:chat_application/presentation/layouts/file_layout.dart';
import 'package:chat_application/presentation/screens/photo_view/photo_view_screen.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:chat_application/presentation/themes/text_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:just_audio/just_audio.dart';
import '../../../../common/utilities/show_snack_bar_message.dart';
import '../../../../domain/entities/group_entitiy.dart';
import '../../../../domain/entities/personal_entity.dart';
import '../../../../main.dart';
import '../../../cubits/edit_discussion/edit_discussion_cubit.dart';
import '../../../cubits/get_id_discussion/cubit/get_id_discussion_cubit.dart';
import '../../../cubits/play_sound/play_sound_cubit.dart';
import '../../../cubits/search/search_text_cubit.dart';
import '../../../layouts/attachment_layout.dart';

class DiscussionItemContentWidget extends StatefulWidget {
  final MessagesEntity message;
  final DiscussionRepliesCubit viewRepliesCubit;
  final String userId;
  final GroupEntity group;
  final PersonalEntity personal;
  final bool isGroup;

  const DiscussionItemContentWidget({
    Key? key,
    required this.message,
    required this.viewRepliesCubit,
    required this.group,
    required this.userId,
    required this.personal,
    required this.isGroup,
  }) : super(key: key);

  @override
  State<DiscussionItemContentWidget> createState() =>
      _DiscussionItemContentWidgetState();
}

class _DiscussionItemContentWidgetState
    extends State<DiscussionItemContentWidget> {
  late GetIdDiscussionCubit getIdDiscCubit;

  List<TextSpan> highLightSearchText(String wordSearch) {
    List<TextSpan> textSpanList = [];
    List<String> tempList = (widget.message.content ?? '').length > 1 &&
            (widget.message.content ?? '').toLowerCase().contains(wordSearch)
        ? (widget.message.content ?? '').split(wordSearch)
        : [(widget.message.content ?? ''), ''];
    int i = 0;

    for (var item in tempList) {
      if ((widget.message.content ?? '').toLowerCase().contains(wordSearch) &&
          i < tempList.length - 1) {
        textSpanList = [
          ...textSpanList,
          TextSpan(text: item),
          TextSpan(
            text: wordSearch,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                background: Paint()..color = Colors.yellow),
          ),
        ];
      } else {
        textSpanList = [...textSpanList, TextSpan(text: item)];
      }
      i++;
    }
    return textSpanList;
  }

  bool isActive = false;
  final editDisCubit = getItInstance<EditDiscussionCubit>();
  final playSoundCubit = getItInstance<PlaySoundCubit>();
  FocusNode focusNode = FocusNode();
  String editText = '';
  //late AudioPlayer player;
  @override
  void initState() {
    getIdDiscCubit = getItInstance<GetIdDiscussionCubit>();
   // player = AudioPlayer();
    super.initState();
  }

  // playNotificatoin() async {
  //   await player.setAsset('assets/sounds/inside_chat.mp3');
  //   player.play();
  //   player.setLoopMode(LoopMode.off);
  // }

  // @override
  // void dispose() {
  //   player.dispose();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    List<TextSpan> textSpanList = [];
    String word = widget.message.content ?? '';
    return BlocBuilder<SearchTextCubit, String>(
      builder: (context, wordSearch) {
        //TODO : refactor this part of code
        //TODO : we can not make the big letter have yellow color
        List<String> tempList =
            word.length > 1 && word.toLowerCase().contains(wordSearch)
                ? word.split(wordSearch)
                : [word, ''];
        int i = 0;

        for (var item in tempList) {
          if (word.toLowerCase().contains(wordSearch) &&
              i < tempList.length - 1) {
            textSpanList = [
              ...textSpanList,
              TextSpan(text: item),
              TextSpan(
                text: wordSearch,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    background: Paint()..color = Colors.yellow),
              ),
            ];
          } else {
            textSpanList = [...textSpanList, TextSpan(text: item)];
          }
          i++;
        }
        return BlocBuilder<GetIdDiscussionCubit, String>(
          builder: (context, editableMessageId) {
            return Container(
              height: widget.message.contentType == 'image' ? 300 : 120,
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
              child: Column(
                children: [
                  (editableMessageId == widget.message.sId)
                      ? Expanded(
                          child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            TextFormField(
                              initialValue: widget.message.content,
                              onChanged: (newContent) {
                                if (newContent != widget.message.content) {
                                  setState(() {
                                    isActive = true;
                                  });
                                } else {
                                  setState(() {
                                    isActive = false;
                                  });
                                }
                                setState(() {
                                  editText = newContent;
                                });
                              },
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: AppColors.textFieldIconColor)),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: AppColors.cornflowerBlue)),
                              ),
                            ),
                            SizedBox(
                              height: 20,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  BlocBuilder<EditDiscussionCubit,
                                      EditDiscussionState>(
                                    builder: (context, state) {
                                      return IconButton(
                                        onPressed: () async {
                                          editDisCubit.editMessage(
                                              context: context,
                                              isGroup: widget.isGroup,
                                              group: widget.group,
                                              personal: widget.personal,
                                              discussionId:
                                                  widget.message.sId ?? '',
                                              discussionContent: editText);

                                          if (state
                                              is EditDiscussionLoading) {
                                            logger.w('edit disc loading ');
                                          }
                                          if (state is EditDiscussionError) {
                                            logger.w(state.message);
                                            showSnackBarMessage(
                                                context, state.message);
                                          }
                                          if (state
                                              is EditDiscussionSuccessfully) {
                                            logger.w('success');
                                          }
                                          getIdDiscCubit
                                              .onClearNewEditForDiscussion();
                                        },
                                        icon: Icon(Icons.save,
                                            size: 20,
                                            color: isActive
                                                ? AppColors.orchid
                                                : AppColors.hintTextColor),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      getIdDiscCubit
                                          .onClearNewEditForDiscussion();
                                    },
                                    icon: const Icon(
                                      Icons.clear,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ))
                      : 
                      // BlocBuilder<PlaySoundCubit, bool>(
                      //     builder: (context, soundState) {
                      //       if (soundState) {
                      //         playNotificatoin();

                      //         playSoundCubit.closeSound();
                      //       }
                      //       return 
                            Expanded(
                              child: widget.message.contentType == 'image'
                                  ? ImageLayout(
                                      onTab: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    PhotoViewScreen(
                                                        image: widget
                                                                .message
                                                                .fileEntity
                                                                ?.url ??
                                                            '')));
                                      },
                                      image: widget.message.fileEntity?.url,
                                    )
                                  : widget.message.contentType == 'file'
                                      ? FileLayout(
                                          file: widget.message.fileEntity)
                                      : AutoDirection(
                                          text:
                                              (widget.message.content ?? ''),
                                          child: SizedBox(
                                            width: double.infinity,
                                            child: RichText(
                                              textAlign: TextAlign.start,
                                              softWrap: true,
                                              maxLines: 4,
                                              overflow: TextOverflow.ellipsis,
                                              text: TextSpan(
                                                style: TextThemes
                                                    .discussionContentStyle,
                                                children: textSpanList,
                                              ),
                                            ),
                                          ),
                                        ),
                          //   );
                          // },
                        ),
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/svgs/like_icon.svg',
                          color: AppColors.cornflowerBlue,
                          width: 16.w,
                          height: 16.h,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${widget.message.likesList.length}',
                          style: TextThemes.discussionTitleStyle
                              .copyWith(color: Colors.grey, fontSize: 12),
                        ),
                        const Spacer(),
                        BlocBuilder<DiscussionRepliesCubit, List<String>>(
                          bloc: widget.viewRepliesCubit,
                          builder: (context, viewList) {
                            return GestureDetector(
                              onTap: () {
                                if (widget.message.replyList.isNotEmpty) {
                                  if (viewList.contains(widget.message.sId)) {
                                    widget.viewRepliesCubit.hideReplies(
                                        widget.message.sId ?? '');
                                  } else {
                                    widget.viewRepliesCubit.showReplies(
                                        widget.message.sId ?? '');
                                  }
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(2.0),
                                child: Text(
                                  '${widget.message.replyList.length} ${TranslationConstants.replay.t(context)}',
                                  style: TextThemes.discussionTitleStyle
                                      .copyWith(
                                          color: Colors.grey,
                                          fontSize: 12,
                                          decoration:
                                              TextDecoration.underline),
                                ),
                              ),
                            );
                          },
                        )
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
