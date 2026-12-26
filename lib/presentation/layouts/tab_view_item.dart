import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../themes/app_colors.dart';
import 'notification_number.dart';

class TabViewItem extends StatelessWidget {
  final String title;
  final bool isSelected;
  final int notificationNumber;
  final Function? onTab;
  const TabViewItem(
      {Key? key,
      required this.title,
      this.notificationNumber = 0,
      this.onTab,
      this.isSelected = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTab == null ? null : onTab!();
      },
      child: Padding(
        padding: EdgeInsets.only(top: 16.h),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      color: AppColors.cornflowerBlue,
                      fontWeight: FontWeight.w500,
                      fontSize: 16),
                ),
                SizedBox(width: 4.w),
                notificationNumber > 0
                    ? NotificationNumber(num: notificationNumber.toString())
                    : const SizedBox(),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.cornflowerBlue
                      : AppColors.screenBackgroundColor,
                  borderRadius: const BorderRadius.all(Radius.circular(4))),
              height: 5,
            )
          ],
        ),
      ),
    );
  }
}
