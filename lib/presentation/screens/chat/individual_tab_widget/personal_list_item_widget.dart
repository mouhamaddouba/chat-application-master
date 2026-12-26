import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/common/utilities/convert_date_to_readable_format.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/share_discussion_group/share_discussion_group_cubit.dart';
import 'package:chat_application/presentation/cubits/share_message/share_message_cubit.dart';
import 'package:chat_application/presentation/cubits/user_status/user_status_cubit.dart';
import 'package:chat_application/presentation/layouts/custom_online_point_layout.dart';
import 'package:chat_application/presentation/screens/conversation/conversation_screen.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../layouts/notification_number.dart';

class PersonalListItemWidget extends StatelessWidget {
  final UserEntity user;
  final PersonalEntity personal;
  final bool isSharedItem;
  final MessagesEntity? message;
  final  double? fontSize;
  const PersonalListItemWidget({
    Key? key,
    required this.user,
    this.fontSize,
    required this.personal,
    this.message,
    this.isSharedItem = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final memberCubit = getItInstance<ShareDiscussionGroupCubit>();
    final shareMessageCubit = getItInstance<ShareMessageCubit>();
    return Column(children: [
      BlocBuilder<ShareDiscussionGroupCubit, List<String>>(
        bloc: memberCubit,
        builder: (context, selectedItems) {
          return BlocListener<ShareMessageCubit, ShareMessageState>(
            bloc: shareMessageCubit,
            listener: (context, state) {
              if (state is ShareMessageSuccessfully) {
                Navigator.pop(context);
              }
            },
            child: GestureDetector(
              onTap: () {
                if (isSharedItem) {
                  shareMessageCubit.shareMessage(
                      context: context,
                      isGroup: false,
                      group: GroupEntity(),
                      personal: personal,
                      messages: message ?? MessagesEntity());
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                       settings: const RouteSettings(name: 'ConversationScreen'),
                      builder: (context) => ConversationScreen(
                        user: user,
                        isGroup: false,
                        personal: personal,
                        name: personal.name,
                        image: personal.logo,
                      ),
                    ),
                  );
                }
              },
              child: Container(
                color: AppColors.replyPageBackgroundColor,
                height:(fontSize == 1.4)? 75.h:70.h,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      children: [
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 10.w),
                          width: 50.w,
                          height: 50.h,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(50),
                            child: CachedNetworkImage(
                              imageUrl: personal.logo ?? '',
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
                        BlocBuilder<UserStatusCubit, List<String>>(
                            builder: (context, onlineMembers) {
                          return Positioned(
                            bottom: 4,
                            right: 10,
                            child: CustomOnlinePointLayout(
                              color: onlineMembers
                                      .contains(personal.userDataEntity?.sId)
                                  ? AppColors.onlineColor
                                  : AppColors.offlineColor,
                            ),
                          );
                        })
                      ],
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            personal.name ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20.sp,
                                color: AppColors.chatTitleColor),
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            personal.messageList.isNotEmpty
                                ? personal.messageList.first.content ?? ''
                                : '',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontWeight: (personal.newNotifications ?? 0) > 0
                                    ? FontWeight.bold
                                    : FontWeight.w400,
                                fontSize: (personal.newNotifications ?? 0) > 0
                                    ? 16.sp
                                    : 14.sp,
                                color: (personal.newNotifications ?? 0) > 0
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
                            personal.messageList.isNotEmpty
                                ? convertDateToReadableFormat(
                                    personal.messageList.last.createdDate ?? '')
                                : '',
                            style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 12.sp,
                                color: AppColors.chatSucTitleColor),
                          ),
                          
                          SizedBox(height:(fontSize == 1.4)?0.h:8.h),
                          (personal.newNotifications ?? 0) > 0
                              ? NotificationNumber(
                                  num: personal.newNotifications.toString(),
                                )
                              : SizedBox(width: 22.w, height: 22.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      const SizedBox(
        height: 1,
        child: Divider(
          color: AppColors.screenBackgroundColor,
        ),
      ),
    ]);
  }
}
