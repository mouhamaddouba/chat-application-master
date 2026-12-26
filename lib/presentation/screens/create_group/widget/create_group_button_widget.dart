import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreateGroupButtonWidget extends StatefulWidget {
  final bool isActive;
  final Function? onPressed;
  final bool isLoading;
  const CreateGroupButtonWidget(
      {Key? key, this.isActive = true, this.onPressed, this.isLoading = false})
      : super(key: key);

  @override
  State<CreateGroupButtonWidget> createState() =>
      _CreateGroupButtonWidgetState();
}

class _CreateGroupButtonWidgetState extends State<CreateGroupButtonWidget> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 32.h),
      child: Container(
        decoration: BoxDecoration(
          color: !widget.isActive ? AppColors.hintTextColor : null,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          gradient: widget.isActive
              ? const LinearGradient(
                  colors: [AppColors.orchid, AppColors.cornflowerBlue],
                  begin: FractionalOffset(0.9, 0.0),
                  end: FractionalOffset(0.0, 1.0),
                  stops: [0.0, 1.0],
                )
              : null,
        ),
        width: 380.w,
        height: 60.h,
        child: GestureDetector(
          onTap: () {
            widget.onPressed == null
                ? null
                : widget.isActive
                    ? widget.onPressed!()
                    : null;
          },
          child: widget.isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white))
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/svgs/check_circle.svg',
                      width: 18.94.w,
                      height: 18.94.h,
                      color: Colors.white,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      TranslationConstants.createGroup.t(context),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
