import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../themes/app_colors.dart';

class RowIconsTextFieldWidget extends StatelessWidget {
  const RowIconsTextFieldWidget({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(right: 12.35.w, top: 5.h, bottom: 4.83.h),
          child: SizedBox(
            width: 16.82.w,
            height: 19.22.h,
            child: IconButton(
                onPressed: () {},
                icon: Transform.rotate(
                  angle: -44.8,
                  child: Icon(
                    Icons.attachment_rounded,
                    size: 18.sp,
                    color: AppColors.textFieldIconColor,
                  ),
                )),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            left: 2.w,
            right: 15.w,
            bottom: 50.h,
          ),
          child: SizedBox(
            width: 19.27.w,
            height: 19.27.h,
            child: IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.emoji_emotions,
                size: 19.27.sp,
                color: AppColors.textFieldIconColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
