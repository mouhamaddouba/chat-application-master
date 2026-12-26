import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:chat_application/presentation/themes/text_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DiscussionItemButtonWidget extends StatelessWidget {
  final String title;
  final String icon;
  final Function? onTab;
  final bool isClicked;
  const DiscussionItemButtonWidget({
    Key? key,
    required this.title,
    required this.icon,
    this.onTab,
    this.isClicked = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          onTab == null ? null : onTab!();
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              icon,
              color: isClicked
                  ? AppColors.cornflowerBlue
                  : AppColors.discussionTextColor,
              width: 15.w,
              height: 15.h,
            ),
            SizedBox(width: 4.w),
            Text(title,
                style: TextThemes.discussionContentStyle.copyWith(
                  fontSize: 12,
                  color: isClicked
                      ? AppColors.cornflowerBlue
                      : AppColors.discussionTextColor,
                )),
          ],
        ),
      ),
    );
  }
}
