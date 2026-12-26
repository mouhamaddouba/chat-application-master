import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common/constants/translation_constants.dart';
import '../../../themes/app_colors.dart';
import '../../../themes/text_themes.dart';
import 'like_count_replay_item_widget.dart';

class ReplayOnDiscussionItemWidget extends StatelessWidget {
  const ReplayOnDiscussionItemWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 25.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: Image.asset(
                'assets/images/person1.jfif',
                width: 35,
                height: 35,
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                      color: AppColors.replyBackgroundColor,
                      borderRadius: BorderRadius.circular(16)),
                  child: Text(
                      'UI belongs to UX, and it’s a narrower term. It applies specifically to the visual side of user interactions with digital systems and is concerned. UI belongs to UX, and it’s a narrower term. It applies specifically to the visual side of user interactions with digital systems and is concerned.',
                      maxLines: 20,
                      overflow: TextOverflow.ellipsis,
                      style: TextThemes.replayTitleStyle),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 15),
                        Text('2h', style: TextThemes.discussionDateStyle),
                        const SizedBox(width: 10),
                        Text(TranslationConstants.like.t(context),
                            style: TextThemes.discussionDateStyle),
                      ],
                    ),
                    const LikeCountReplayItemWidget(
                      likeOnRight: true,
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
