import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:chat_application/presentation/themes/text_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../cubits/get_id_discussion/cubit/get_id_discussion_cubit.dart';
import 'discussion_bottom_sheet_options_widget.dart';

class DiscussionItemHeaderWidget extends StatelessWidget {
  final String name;
  final String image;
  final String date;
  final String? linkDoc;
  final String idMessage;
  final String userId;
  final MessagesEntity message;

  const DiscussionItemHeaderWidget({
    Key? key,
    required this.name,
    required this.image,
    required this.date,
    required this.userId,
    required this.message,
    required this.idMessage,
    this.linkDoc,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final getIdDiscCubit = getItInstance<GetIdDiscussionCubit>();
    return Container(
      height: 50,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(right: 16.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: CachedNetworkImage(
                      imageUrl: image,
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
              ),
            ],
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  children: [
                    Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextThemes.discussionTitleStyle,
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 4.h, right: 2.w, left: 2.w),
                      child: SvgPicture.asset(
                        'assets/svgs/arrow_forward_icon.svg',
                        color: AppColors.discussionTextColor,
                        width: 12.w,
                        height: 12.h,
                      ),
                    ),
                    linkDoc != null
                        ? Text(
                            linkDoc!,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextThemes.discussionTitleStyle.copyWith(
                                color: AppColors.discussionShuraLinkedColor,
                                fontWeight: FontWeight.bold),
                          )
                        : const SizedBox(),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Text(
                    date,
                    style: TextThemes.discussionDateStyle,
                  ),
                )
              ],
            ),
          ),
          (message.status == 'archive' || userId != message.senderEntity!.sId)
              ? const SizedBox()
              : SizedBox(
                  height: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      bottom: 10.0,
                    ),
                    child: GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                              context: context,
                              builder: (context) =>
                                  DiscussionBottomSheetOptionsWidget(
                                    idDisc: idMessage,
                                    messageContentType:
                                        message.contentType ?? '',
                                    getIdDiscCubit: getIdDiscCubit,
                                  ));
                        },
                        child: const Icon(
                          Icons.more_vert,
                          size: 25,
                          color: AppColors.discussionTextColor,
                        )),
                  ),
                )
        ],
      ),
    );
  }
}
