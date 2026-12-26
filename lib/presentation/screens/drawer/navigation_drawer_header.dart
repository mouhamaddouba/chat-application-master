import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/presentation/layouts/custom_online_point_layout.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NavigationDrawerHeader extends StatelessWidget {
  final String profileImage;
  final String userName;
  const NavigationDrawerHeader(
      {Key? key, required this.profileImage, required this.userName})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      color: AppColors.cornflowerBlue,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            margin: EdgeInsets.symmetric(horizontal: 5.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: CachedNetworkImage(
                imageUrl: profileImage,
                placeholder: (context, url) => const Padding(
                  padding: EdgeInsets.all(2.0),
                  child: CircularProgressIndicator(
                    color: AppColors.cornflowerBlue,
                    strokeWidth: 1,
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
          ),
          SizedBox(height: 8.h),
          Text(
            userName,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
