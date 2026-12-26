import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/common/utilities/convert_date_to_readable_format.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/search/search_text_cubit.dart';
import 'package:chat_application/presentation/cubits/share_discussion_group/share_discussion_group_cubit.dart';
import 'package:chat_application/presentation/cubits/share_message/share_message_cubit.dart';
import 'package:chat_application/presentation/screens/conversation/conversation_screen.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../layouts/notification_number.dart';

class GroupListItemWidget extends StatefulWidget {
  final UserEntity user;
  final GroupEntity group;
  final bool isShareItem;
  final MessagesEntity? message;
  final double? fontSize;
  const GroupListItemWidget({
    Key? key,
    required this.user,
    required this.group,
    this.message,
    this.fontSize,
    this.isShareItem = false,
  }) : super(key: key);
  @override
  State<GroupListItemWidget> createState() => _GroupListItemWidgetState();
}

class _GroupListItemWidgetState extends State<GroupListItemWidget> {
  late SearchTextCubit searchCubit;

  @override
  void initState() {
    searchCubit = BlocProvider.of<SearchTextCubit>(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final groupCubit = getItInstance<ShareDiscussionGroupCubit>();
    final shareMessageCubit = getItInstance<ShareMessageCubit>();
    return BlocBuilder<ShareDiscussionGroupCubit, List<String>>(
      bloc: groupCubit,
      builder: (context, selectedItems) {
        return Column(
          children: [
            BlocListener<ShareMessageCubit, ShareMessageState>(
              bloc: shareMessageCubit,
              listener: (context, state) {
                if (state is ShareMessageSuccessfully) {
                  Navigator.pop(context);
                }
              },
              child: GestureDetector(
                onTap: () {
                  widget.isShareItem
                      ? shareMessageCubit.shareMessage(
                          context: context,
                          isGroup: true,
                          group: widget.group,
                          personal: PersonalEntity(),
                          messages: widget.message ?? MessagesEntity())
                      : Navigator.push(
                          context,
                          MaterialPageRoute(
                            settings:
                                const RouteSettings(name: 'ConversationScreen'),
                            builder: (context) => ConversationScreen(
                              user: widget.user,
                              isGroup: true,
                              group: widget.group,
                              name: widget.group.name,
                              image: widget.group.logo,
                            ),
                          ),
                        );
                },
                child: Container(
                  color: selectedItems.contains(widget.group.sId ?? '0')
                      ? AppColors.discussionBottomBar
                      : AppColors.replyPageBackgroundColor,
                  height: (widget.fontSize == 1.4) ? 80.h : 70.h,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 10.w),
                        width: 50.w,
                        height: 50.h,
                        child: CachedNetworkImage(
                          imageUrl: widget.group.logo ?? '',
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
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.group.name ?? '',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20.sp,
                                  color: AppColors.chatTitleColor),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              widget.group.messageList.isNotEmpty
                                  ? widget.group.messageList.last.content ?? ''
                                  : '',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              softWrap: true,
                              style: TextStyle(
                                  fontWeight:
                                      (widget.group.newNotifications ?? 0) > 0
                                          ? FontWeight.bold
                                          : FontWeight.w400,
                                  fontSize:
                                      (widget.group.newNotifications ?? 0) > 0
                                          ? 16.sp
                                          : 14.sp,
                                  color:
                                      (widget.group.newNotifications ?? 0) > 0
                                          ? AppColors.chatTitleColor
                                          : AppColors.chatSucTitleColor),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(height: 2.h),
                            Text(
                              widget.group.messageList.isNotEmpty
                                  ? convertDateToReadableFormat(widget
                                          .group.messageList.last.createdDate ??
                                      '')
                                  : '',
                              style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 12.sp,
                                  color: AppColors.chatSucTitleColor),
                            ),
                            SizedBox(
                                height: (widget.fontSize == 1.4) ? 0.h : 8.h),
                            (widget.group.newNotifications ?? 0) > 0
                                ? NotificationNumber(
                                    num: widget.group.newNotifications
                                        .toString(),
                                  )
                                : SizedBox(
                                    width: 20.w,
                                    height: 20.h,
                                  ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 1,
              child: Divider(
                color: AppColors.screenBackgroundColor,
              ),
            ),
          ],
        );
      },
    );
  }
}
