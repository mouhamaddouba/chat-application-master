import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../themes/app_colors.dart';

class SelectMemberButton extends StatelessWidget {
  final bool isActive;
  final Function? onTab;
  const SelectMemberButton({Key? key, this.isActive = true, this.onTab})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 428.w,
      height: 100.66.h,
      color: AppColors.discussionBottomBar,
      padding: EdgeInsets.symmetric(vertical: 18.33.h, horizontal: 182.w),
      child: Container(
        width: 64.w,
        height: 64.h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? null : AppColors.hintTextColor,
          gradient: isActive
              ? const LinearGradient(
                  colors: [AppColors.orchid, AppColors.cornflowerBlue],
                  begin: FractionalOffset(0.9, 0.0),
                  end: FractionalOffset(0.0, 1.0),
                  stops: [0.0, 1.0])
              : null,
        ),
        child: IconButton(
          onPressed: () {
            if (isActive) {
              onTab == null ? null : onTab!();
            }
          },
          icon: SvgPicture.asset(
            'assets/svgs/arrowLeft_icon.svg',
            width: 20.w,
            height: 20.h,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
