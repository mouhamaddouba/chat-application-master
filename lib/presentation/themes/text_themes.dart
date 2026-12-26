//TODO: Put Text Themes Here
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TextThemes {
  const TextThemes._();

  static TextStyle get kBlackTitle => TextStyle(
      fontSize: 32.sp, color: Colors.black, fontWeight: FontWeight.w400);

  static TextStyle get kBlackSubTitle => TextStyle(
      fontSize: 22.sp, color: Colors.black, fontWeight: FontWeight.w300);

  static TextStyle get kBlackSmallText =>
      TextStyle(fontSize: 14.sp, color: Colors.black);

  static TextStyle get discussionTitleStyle => TextStyle(
      fontSize: 14.sp,
      color: AppColors.discussionTextColor,
      fontWeight: FontWeight.w500);
  static TextStyle get replayTitleStyle => TextStyle(
      fontSize: 12.sp,
      color: AppColors.discussionTextColor,
      fontWeight: FontWeight.w500);
  static TextStyle get discussionContentStyle =>
      TextStyle(fontSize: 14.sp, color: AppColors.discussionTextColor);

  static TextStyle get discussionDateStyle =>
      TextStyle(fontSize: 10.sp, color: Colors.grey);
}
