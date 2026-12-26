import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/discussion_repalies/discussion_repalies_cubit.dart';
import 'package:chat_application/presentation/cubits/emoji/emoji_cubit.dart';
import 'package:chat_application/presentation/layouts/vertical_colored_tab_layout.dart';
import 'package:chat_application/presentation/screens/conversation/widget/discussion_item_content_widget.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../cubits/archive_discussion/archive_discussion_cubit.dart';
import 'archive_discussion_item_widget.dart';
import 'discussion_bottom_close_widget.dart';
import 'discussion_item_buttons_bar_widget.dart';
import 'discussion_item_header_widget.dart';
import 'discussion_item_send_replay_widget.dart';

class DiscussionListItemWidget extends StatefulWidget {
  final bool isAttachment;
  final MessagesEntity message;
  final ArchiveDiscussionCubit archiveCubit;
  final GroupEntity? group;
  final PersonalEntity? personal;
  final bool isGroup;
  final UserEntity user;

  const DiscussionListItemWidget({
    Key? key,
    required this.user,
    required this.message,
    required this.archiveCubit,
    required this.isGroup,
    this.isAttachment = false,
    this.group,
    this.personal,
  }) : super(key: key);

  @override
  State<DiscussionListItemWidget> createState() =>
      _DiscussionListItemWidgetState();
}

class _DiscussionListItemWidgetState extends State<DiscussionListItemWidget> {
  late EmojiCubit emojiCubit;

  final messages = [];
  @override
  void initState() {
    emojiCubit = getItInstance<EmojiCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final viewRepliesCubit = getItInstance<DiscussionRepliesCubit>();
    return BlocBuilder<ArchiveDiscussionCubit, List<String>>(
      builder: (context, archiveDiscussions) {
        return (archiveDiscussions.contains(widget.message.sId))
            ? ArchiveDiscussionItemWidget(
                group: widget.group,
                personal: widget.personal,
                isGroup: widget.isGroup,
                archiveCubit: widget.archiveCubit,
                discussionId: widget.message.sId ?? '-1',
              )
            : Container(
                margin: EdgeInsets.only(left: 8.w, right: 8.w, bottom: 24.h),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          DiscussionItemHeaderWidget(
                              userId: widget.user.id ?? '',
                              message: widget.message,
                              image: widget.message.senderEntity!.img ?? '',
                              name: widget.message.senderEntity!.name ?? '',
                              date: widget.message.createdDate ?? '',
                              idMessage: widget.message.sId ?? ''),
                          DiscussionItemContentWidget(
                             userId: widget.user.id ?? '',
                            group: widget.group ?? GroupEntity(),
                            isGroup: widget.isGroup,
                            personal: widget.personal ?? PersonalEntity(),
                            viewRepliesCubit: viewRepliesCubit,
                            message: widget.message,
                          ),
                          widget.message.status == "archive"
                              ? const SizedBox()
                              : DiscussionItemButtonsBarWidget(
                                  message: widget.message,
                                  user: widget.user,
                                  group: widget.group,
                                  personal: widget.personal,
                                  isGroup: widget.isGroup,
                                  archiveCubit: widget.archiveCubit,
                                  messageId: widget.message.sId ?? '0',
                                  isClose: widget.message.status == "close"),
                          widget.message.status != 'open'
                              ? DiscussionItemBottomCloseWidget(
                                  group: widget.group,
                                  personal: widget.personal,
                                  isGroup: widget.isGroup,
                                  messageId: widget.message.sId ?? '0',
                                  replyList: widget.message.replyList,
                                  isArchived:
                                      widget.message.status == 'archive')
                              : DiscussionItemSendReplyWidget(
                                  user: widget.user,
                                  viewRepliesCubit: viewRepliesCubit,
                                  message: widget.message,
                                  personal: widget.personal ?? PersonalEntity(),
                                  group: widget.group ?? GroupEntity(),
                                  isGroup: widget.isGroup,
                                ),
                        ],
                      ),
                    ),
                    const VerticalColoredTabLayout(
                        color: AppColors.discussionShuraLinkedColor),
                  ],
                ),
              );
      },
    );
  }
}
