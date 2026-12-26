import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UpdateGroupButtonWidget extends StatefulWidget {
  final bool isActive;
  final Function? onPressed;
  final bool isLoading;
  final String title;
  final bool isUpdate;
  const UpdateGroupButtonWidget(
      {Key? key,
      this.isActive = true,
      this.onPressed,
      this.isLoading = false,
      this.title = '',
      this.isUpdate = true})
      : super(key: key);

  @override
  State<UpdateGroupButtonWidget> createState() =>
      _UpdateGroupButtonWidgettState();
}

class _UpdateGroupButtonWidgettState extends State<UpdateGroupButtonWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 25.h, left: 24, right: 24),
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        color: !widget.isActive
            ? AppColors.hintTextColor
            : widget.isUpdate
                ? Colors.green
                : Colors.white,
      ),
      child: GestureDetector(
        onTap: () {
          widget.onPressed == null
              ? null
              : widget.isActive
                  ? widget.onPressed!()
                  : null;
        },
        child: widget.isLoading
            ? const Center(child: CircularProgressIndicator())
            : widget.isUpdate
                ? Center(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/svgs/leave_group.svg',
                        color: AppColors.leaveColor,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        TranslationConstants.leave.t(context),
                        style: const TextStyle(
                          color: AppColors.leaveColor,
                        ),
                      )
                    ],
                  ),
      ),
    );
  }
}
