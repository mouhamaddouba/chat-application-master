import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../themes/app_colors.dart';

class CircularSelectItemsWidget extends StatelessWidget {
  final bool isSelected;
  const CircularSelectItemsWidget({
    Key? key,
    required this.isSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowSelectItemColor,
            spreadRadius: 1,
            blurRadius: 3,
          ),
        ],
        shape: BoxShape.circle,
        gradient: isSelected
            ? const LinearGradient(
                colors: [AppColors.orchid, AppColors.cornflowerBlue],
                begin: FractionalOffset(0.9, 0.0),
                end: FractionalOffset(0.0, 1.0),
                stops: [0.0, 1.0])
            : null,
        color: isSelected ? null : AppColors.replyPageBackgroundColor,
      ),
      child: isSelected
          ? Padding(
              padding: const EdgeInsets.all(4.0),
              child: SvgPicture.asset(
                'assets/svgs/check_icon.svg',
                color: AppColors.replyPageBackgroundColor,
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(4.0),
              child: SvgPicture.asset(
                'assets/svgs/check_icon.svg',
                color: AppColors.shadowSelectItemColor,
                fit: BoxFit.contain,
              ),
            ),
    );
  }
}
