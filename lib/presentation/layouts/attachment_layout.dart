import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ImageLayout extends StatelessWidget {
  final String? image;
  final Function? onTab;
  final double height;
  const ImageLayout(
      {Key? key, required this.image, this.onTab, this.height = 300})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTab == null ? null : onTab!();
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
        child: CachedNetworkImage(
          imageUrl: image ?? '',
          height: height,
          placeholder: (context, url) => const Padding(
            padding: EdgeInsets.all(8.0),
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.cornflowerBlue,
                strokeWidth: 1,
              ),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: AppColors.screenBackgroundColor,
            child: const Icon(
              Icons.person,
              color: AppColors.hintTextColor,
            ),
          ),
        ),
      ),
    );
  }
}
