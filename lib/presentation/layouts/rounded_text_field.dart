import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:chat_application/presentation/themes/text_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RoundedTextField extends StatefulWidget {
  final String hint;
  final String prefixIcon;
  final bool isPassword;
  final Function? onChange;
  final TextEditingController? controller;
  final String? Function(String?)? validate;
  const RoundedTextField(
      {Key? key,
      required this.hint,
      this.onChange,
      this.controller,
      this.validate,
      required this.prefixIcon,
      required this.isPassword})
      : super(key: key);

  @override
  State<RoundedTextField> createState() => _RoundedTextFieldState();
}

class _RoundedTextFieldState extends State<RoundedTextField> {
  bool isPasswordVisible = true;

  @override
  Widget build(BuildContext context) {
    _buildSuffixIcon() {
      return widget.isPassword
          ? InkWell(
              onTap: () {
                setState(() {
                  isPasswordVisible = !isPasswordVisible;
                });
              },
              child: Padding(
                  padding: EdgeInsets.only(left: 5.w),
                  child: isPasswordVisible
                      ? SvgPicture.asset(
                          'assets/svgs/show_pass.svg',
                          color: AppColors.mulledWine,
                          width: 26.w,
                          height: 26.h,
                        )
                      : SvgPicture.asset(
                          'assets/svgs/unshow_pass.svg',
                          color: AppColors.mulledWine,
                          width: 26.w,
                          height: 26.h,
                        )),
            )
          : null;
    }

    _buildPrefixIcon() {
      return Padding(
        padding: EdgeInsets.only(right: 5.0.w),
        child: SvgPicture.asset(
          widget.prefixIcon,
          color: AppColors.mulledWine,
          height: 30.h,
          width: 30.w,
        ),
      );
    }

    _buildTextFieldDecoration() {
      return InputDecoration(
        suffixIcon: _buildSuffixIcon(),
        prefixIcon: _buildPrefixIcon(),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 25,
          minHeight: 25,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 25,
          minHeight: 25,
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.cornflowerBlue),
        ),
        hintText: widget.hint,
        contentPadding: const EdgeInsets.only(bottom: 4),
        hintStyle: TextThemes.kBlackSubTitle
            .copyWith(color: AppColors.hintTextColor, fontSize: 20.sp),
      );
    }

    return Container(
      width: 330.w,
      height: 50.h,
      margin: EdgeInsets.only(bottom: 38.h),
      child: TextFormField(
        controller: widget.controller,
        onChanged: (value) {
          widget.onChange!(value);
        },
        validator: widget.validate,
        keyboardType:
            widget.isPassword ? TextInputType.text : TextInputType.text,
        obscureText: widget.isPassword ? isPasswordVisible : false,
        decoration: _buildTextFieldDecoration(),
        cursorColor: AppColors.cornflowerBlue,
        style: TextThemes.kBlackSubTitle,
      ),
    );
  }
}
