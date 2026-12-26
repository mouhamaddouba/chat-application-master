import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:chat_application/presentation/themes/text_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RoundedButton extends StatelessWidget {
  final String title;
  final Function? onTab;
  final bool? enable;
  final bool loading;
  final Color color;
  final double width;
  final double height;
  final double textSize;
  const RoundedButton({
    Key? key,
    required this.title,
    this.onTab,
    this.loading = false,
    this.color = AppColors.cornflowerBlue,
    this.width = 333,
    this.height = 56,
    this.textSize = 22,
    this.enable = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width.w,
      height: height,
      child: ElevatedButton(
        onPressed: () {
          if (enable!) {
            onTab == null ? null : onTab!();
          }
        },
        style: ElevatedButton.styleFrom(
          primary: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 5.0,
        ),
        child: loading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white))
            : Text(
                title,
                style: TextThemes.kBlackSubTitle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: textSize),
              ),
      ),
    );
  }
}
