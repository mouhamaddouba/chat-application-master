import 'dart:io';
import 'package:chat_application/common/utilities/choose_file_from_phone.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/presentation/cubits/discussion_choose_file/discussion_choose_file_cubit.dart';
import 'package:chat_application/presentation/cubits/emoji/emoji_cubit.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class SendDiscussionBottomWidget extends StatefulWidget {
  final FocusNode focusNode;
  final TextEditingController discussionController;
  final Function? onImageChoose;
  const SendDiscussionBottomWidget({
    Key? key,
    required this.discussionController,
    required this.focusNode,
    this.onImageChoose,
  }) : super(key: key);

  @override
  State<SendDiscussionBottomWidget> createState() =>
      _SendDiscussionBottomWidgetState();
}

class _SendDiscussionBottomWidgetState
    extends State<SendDiscussionBottomWidget> {
  late EmojiCubit emojiCubit;

  @override
  void initState() {
    emojiCubit = getItInstance<EmojiCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final fileCubit = getItInstance<DiscussionChooseFileCubit>();
    return SizedBox(
      width: double.infinity,
      height: 60.h,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SvgPicture.asset('assets/svgs/shura_icon.svg'),
          const VerticalDivider(color: Colors.grey),
          SvgPicture.asset('assets/svgs/baitoko_icon.svg'),
          const VerticalDivider(color: Colors.grey, thickness: 0.6),
          GestureDetector(
            onTap: () async {
              File? imageFile = await chooseFileFromPhone();
              widget.onImageChoose == null
                  ? null
                  : widget.onImageChoose!(imageFile?.path);
              if (imageFile != null) {
                fileCubit.chooseFile(imageFile);
              } else {
                fileCubit.chooseFile(null);
              }
            },
            child: SvgPicture.asset(
              'assets/svgs/attachment_icon.svg',
              color: AppColors.orchid,
              width: 26.w,
              height: 26.h,
            ),
          ),
          const VerticalDivider(color: Colors.grey),
          BlocBuilder<EmojiCubit, TextEditingController?>(
              // bloc: widget.emojiCubit,
              builder: (context, controller) {
            return GestureDetector(
              onTap: () async {
                if (controller != null) {
                  emojiCubit.closeEmoji();
                  FocusManager.instance.primaryFocus
                      ?.requestFocus(widget.focusNode);
                } else {
                  FocusManager.instance.primaryFocus?.unfocus();
                  await Future.delayed(const Duration(milliseconds: 100));
                  emojiCubit.openEmoji(controller: widget.discussionController);
                }
              },
              child: Icon(
                controller != null ? Icons.keyboard : Icons.emoji_emotions,
                color: Colors.black.withOpacity(0.7),
                size: 26,
              ),
            );
          }),
        ],
      ),
    );
  }
}
