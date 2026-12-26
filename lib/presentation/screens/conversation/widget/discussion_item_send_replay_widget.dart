import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/common/utilities/choose_file_from_phone.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/discussion_repalies/discussion_repalies_cubit.dart';
import 'package:chat_application/presentation/cubits/emoji/emoji_cubit.dart';
import 'package:chat_application/presentation/cubits/send_replay/send_replay_cubit.dart';
import 'package:chat_application/presentation/cubits/uploade_file/uploade_file_cubit.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:chat_application/presentation/themes/text_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path/path.dart';
import 'discussion_replay_item_widget.dart';

class DiscussionItemSendReplyWidget extends StatefulWidget {
  final MessagesEntity message;
  final DiscussionRepliesCubit viewRepliesCubit;
  final bool isGroup;
  final GroupEntity group;
  final PersonalEntity personal;
  final UserEntity user;
  const DiscussionItemSendReplyWidget(
      {Key? key,
      required this.viewRepliesCubit,
      required this.message,
      required this.isGroup,
      required this.personal,
      required this.group,
      required this.user})
      : super(key: key);

  @override
  State<DiscussionItemSendReplyWidget> createState() =>
      _DiscussionItemSendReplyWidgetState();
}

class _DiscussionItemSendReplyWidgetState
    extends State<DiscussionItemSendReplyWidget> {
  String replayText = '';
  TextEditingController replayController = TextEditingController();
  late SendReplayCubit sendReplayCubit;
  late EmojiCubit emojiCubit;
  FocusNode focusNode = FocusNode();

  @override
  void initState() {
    sendReplayCubit = getItInstance<SendReplayCubit>();
    emojiCubit = getItInstance<EmojiCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final uploadFileCubit = getItInstance<UploadFileCubit>();
    return widget.message.status != "archive"
        ? BlocProvider(
            create: (context) => sendReplayCubit,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          decoration: const ShapeDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xffEAEAF5), Color(0xFFffffff)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.0, 0.4],
                              tileMode: TileMode.clamp,
                            ),
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey, width: 0.2),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(20.0)),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 30,
                                  child: TextField(
                                    controller: replayController,
                                    focusNode: focusNode,
                                    onTap: () {
                                      emojiCubit.closeEmoji();
                                    },
                                    onChanged: (newText) {
                                      setState(() {
                                        replayText = newText;
                                      });
                                    },
                                    decoration: InputDecoration(
                                        hintText: TranslationConstants
                                            .writeAReplay
                                            .t(context),
                                        hintStyle: TextThemes
                                            .discussionContentStyle
                                            .copyWith(color: Colors.grey),
                                        border: InputBorder.none,
                                        contentPadding: const EdgeInsets.only(
                                            left: 12,
                                            right: 8,
                                            bottom: 0,
                                            top: -18)),
                                  ),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              BlocListener<UploadFileCubit, UploadFileState>(
                                bloc: uploadFileCubit,
                                listener: (context, state) {
                                  if (state is UploadFileSuccessfully) {
                                    sendReplayCubit.sendReplay(
                                      content: '',
                                      context: context,
                                      discussionId: widget.message.sId ?? '',
                                      isGroup: widget.isGroup,
                                      group: widget.group,
                                      file: state.file,
                                      personal: widget.personal,
                                    );
                                  }
                                },
                                child: GestureDetector(
                                  onTap: () async {
                                    final file = await chooseFileFromPhone();
                                    if (file != null) {
                                      await uploadFileCubit.uploadAttachment(
                                          context: context,
                                          fileName: basenameWithoutExtension(
                                              file.path),
                                          filePath: file.path,
                                          tmpName: extension(file.path)
                                              .replaceRange(0, 1, ''));
                                    }
                                  },
                                  child: SvgPicture.asset(
                                      'assets/svgs/attachment_icon.svg',
                                      width: 20.w,
                                      height: 20.h,
                                      color: AppColors.discussionTextColor),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              BlocBuilder<EmojiCubit, TextEditingController?>(
                                  builder: (context, controller) {
                                return GestureDetector(
                                  onTap: () async {
                                    if (controller != null) {
                                      emojiCubit.closeEmoji();
                                      FocusManager.instance.primaryFocus
                                          ?.requestFocus(focusNode);
                                    } else {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      await Future.delayed(
                                          const Duration(milliseconds: 100));
                                      emojiCubit.openEmoji(
                                          controller: replayController);
                                    }
                                  },
                                  child: SvgPicture.asset(
                                      'assets/svgs/emoji_icon.svg',
                                      width: 18.w,
                                      height: 18.h,
                                      color: AppColors.discussionTextColor),
                                );
                              }),
                              SizedBox(width: 6.w),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (replayText != '') {
                            sendReplayCubit.sendReplay(
                              content: replayText,
                              context: context,
                              discussionId: widget.message.sId ?? '',
                              isGroup: widget.isGroup,
                              group: widget.group,
                              personal: widget.personal,
                            );
                            replayController.clear();
                            setState(() {
                              replayText = '';
                            });
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                          child: SvgPicture.asset(
                            'assets/svgs/send_icon.svg',
                            color: AppColors.discussionTextColor,
                            width: 20.w,
                            height: 20.h,
                          ),
                        ),
                      )
                    ],
                  ),
                  Builder(builder: (context) {
                    return BlocBuilder<DiscussionRepliesCubit, List<String>>(
                      bloc: widget.viewRepliesCubit,
                      builder: (context, viewReplies) {
                        return viewReplies.contains(widget.message.sId ?? '')
                            ? Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Column(
                                  children: [
                                    for (int i = 0;
                                        i < widget.message.replyList.length;
                                        i++)
                                      DiscussionReplayItemWidget(
                                        isMyReplay: widget.message.replyList[i]
                                                .senderEntity?.sId ==
                                            widget.user.id,
                                        reply: widget.message.replyList[i],
                                      ),
                                  ],
                                ),
                              )
                            : const SizedBox();
                      },
                    );
                  }),
                ],
              ),
            ),
          )
        : const SizedBox();
  }
}
