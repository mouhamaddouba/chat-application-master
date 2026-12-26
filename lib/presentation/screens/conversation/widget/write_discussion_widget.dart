import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/main.dart';
import 'package:chat_application/presentation/cubits/new_message/new_message_cubit.dart';
import 'package:chat_application/presentation/cubits/uploade_file/uploade_file_cubit.dart';
import 'package:chat_application/presentation/cubits/view_send_box/view_discussion_box_cubit.dart';
import 'package:chat_application/presentation/layouts/emoji_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path/path.dart';
import '../../../../common/constants/translation_constants.dart';
import '../../../../di/git_it.dart';
import '../../../cubits/emoji/emoji_cubit.dart';
import '../../../themes/app_colors.dart';
import 'send_discussion_bottom_widget.dart';

class WriteDiscussionWidget extends StatefulWidget {
  final String chatId;
  final bool isGroup;
  final GroupEntity group;
  final PersonalEntity personal;
  const WriteDiscussionWidget(
      {Key? key,
      required this.chatId,
      required this.isGroup,
      required this.group,
      required this.personal})
      : super(key: key);
  @override
  State<WriteDiscussionWidget> createState() => _WriteDiscussionWidgetState();
}

class _WriteDiscussionWidgetState extends State<WriteDiscussionWidget> {
  FocusNode focusNode = FocusNode();
  TextEditingController discussionController = TextEditingController();
  String discussionContent = '';

  @override
  Widget build(BuildContext context) {
    final sendBoxCubit = getItInstance<SendBoxCubit>();
    final emojiCubit = getItInstance<EmojiCubit>();
    final uploadFileCubit = getItInstance<UploadFileCubit>();
    final addMessageCubit = getItInstance<NewMessageCubit>();
    return BlocBuilder<SendBoxCubit, bool>(
      bloc: sendBoxCubit,
      builder: (context, isClicked) {
        return BlocBuilder<EmojiCubit, TextEditingController?>(
          bloc: emojiCubit,
          builder: (context, controller) {
            return Container(
              padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
              width: MediaQuery.of(context).size.width,
              height: controller != null
                  ? isClicked
                      ? 410.h
                      : 360.h
                  : isClicked
                      ? 130.h
                      : 55.0,
              color: AppColors.writeDiscussionCardColor,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      sendBoxCubit.viewSendBox();
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Container(
                          width: 365.w,
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: AppColors.writeDiscussionBoxColor,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(10),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.5),
                                spreadRadius: 5,
                                blurRadius: 7,
                                offset: const Offset(
                                    0, 3), // changes position of shadow
                              ),
                            ],
                          ),
                          child: Center(
                            child: isClicked
                                ? TextField(
                                    controller: discussionController,
                                    onChanged: (value) {
                                      setState(() {
                                        discussionContent = value;
                                      });
                                    },
                                    focusNode: focusNode,
                                    onTap: () {
                                      emojiCubit.closeEmoji();
                                    },
                                    decoration: InputDecoration(
                                        hintText: TranslationConstants
                                            .writeYourDiscussion
                                            .t(context),
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.all(12)),
                                  )
                                : Text(
                                    TranslationConstants.writeYourDiscussion
                                        .t(context),
                                    style: TextStyle(
                                        fontSize: 24.sp,
                                        color:
                                            AppColors.writeDiscussionCardColor),
                                  ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: isClicked
                              ? GestureDetector(
                                  onTap: () {
                                    if (discussionContent.isNotEmpty) {
                                      addMessageCubit.addMessage(
                                          context: context,
                                          group: widget.group,
                                          personal: widget.personal,
                                          content: discussionContent,
                                          isGroup: widget.isGroup);
                                      setState(() {
                                        discussionContent = '';
                                      });
                                      discussionController.clear();
                                    }
                                  },
                                  child: SvgPicture.asset(
                                    'assets/svgs/send_icon.svg',
                                    color: discussionContent.isNotEmpty
                                        ? AppColors.cornflowerBlue
                                        : AppColors.hintTextColor,
                                    width: 32.w,
                                    height: 32.h,
                                  ),
                                )
                              : SvgPicture.asset(
                                  'assets/svgs/add.svg',
                                  color: AppColors.cornflowerBlue,
                                  width: 32.w,
                                  height: 32.h,
                                ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  isClicked
                      ? BlocConsumer<UploadFileCubit, UploadFileState>(
                          bloc: uploadFileCubit,
                          listener: (context, fileState) {
                            if (fileState is UploadFileSuccessfully) {
                              logger.e('UploadFileSuccessfully');
                              logger.e(fileState.file.url);

                              FileEntity file = fileState.file;
                              addMessageCubit.addMessage(
                                  context: context,
                                  group: widget.group,
                                  personal: widget.personal,
                                  content: '',
                                  isGroup: widget.isGroup,
                                  file: file);
                            }
                            if (fileState is UploadFileLoading) {
                              //TODO:add loading layout to the message list
                            }
                            if (fileState is UploadFileError) {
                              //TODO: show error message
                            }
                          },
                          builder: (context, uploadFileState) {
                            return SendDiscussionBottomWidget(
                              discussionController: discussionController,
                              focusNode: focusNode,
                              onImageChoose: (path) async {
                                await uploadFileCubit.uploadAttachment(
                                    context: context,
                                    fileName: basenameWithoutExtension(path),
                                    filePath: path,
                                    tmpName:
                                        extension(path).replaceRange(0, 1, ''));
                              },
                            );
                          })
                      : const SizedBox(),
                  controller != null
                      ? EmojiLayout(
                          onSelectEmoji: (emoji) {
                            controller.text = controller.text + emoji.emoji;
                          },
                        )
                      : const SizedBox(),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
