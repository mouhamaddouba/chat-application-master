import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/replay_entity.dart';
import 'package:chat_application/main.dart';
import 'package:chat_application/presentation/cubits/change_status/change_status_cubit.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:chat_application/presentation/themes/text_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'discussion_replay_item_widget.dart';

class DiscussionItemBottomCloseWidget extends StatelessWidget {
  final List<ReplayEntity> replyList;
  final bool isArchived;
  final String messageId;
  final bool isGroup;
  final GroupEntity? group;
  final PersonalEntity? personal;
  const DiscussionItemBottomCloseWidget({
    Key? key,
    required this.isArchived,
    required this.replyList,
    required this.isGroup,
    required this.messageId,
    this.group,
    this.personal,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final changeStatusCubit = getItInstance<ChangeStatusCubit>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: replyList.isNotEmpty
              ? DiscussionReplayItemWidget(
                  reply: replyList[replyList.length - 1],
                )
              : const SizedBox(),
        ),
        isArchived ? const SizedBox() : const Divider(),
        isArchived
            ? GestureDetector(
                onTap: () {
                  changeStatusCubit.changeStatus(
                    context: context,
                    isGroup: isGroup,
                    group: group,
                    personal: personal,
                    status: 'close',
                    discussionId: messageId,
                  );
                },
                child: Container(
                  height: 26,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                      color: AppColors.archivedColor,
                      borderRadius:
                          BorderRadius.only(bottomLeft: Radius.circular(8))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/svgs/restore_icon.svg',
                        color: Colors.white,
                        width: 16.w,
                        height: 16.h,
                      ),
                      const SizedBox(width: 4),
                      Text(TranslationConstants.reStore.t(context),
                          style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              )
            : Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(TranslationConstants.closeArchiveMsg.t(context),
                    textAlign: TextAlign.center,
                    style: TextThemes.discussionDateStyle),
              ),
      ],
    );
  }
}
