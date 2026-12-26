import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreateGroupMemberItemWidget extends StatelessWidget {
  final PersonalEntity personal;
  final bool isSelected;
  final Function? onDelete;
  const CreateGroupMemberItemWidget(
      {Key? key,
      required this.personal,
      this.isSelected = false,
      this.onDelete})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60.h,
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(5))),
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: 10.w),
            width: 50.w,
            height: 50.h,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: CachedNetworkImage(
                imageUrl: personal.logo ?? '',
                placeholder: (context, url) => const Padding(
                  padding: EdgeInsets.all(8.0),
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
          SizedBox(height: 6.h),
          Expanded(
            child: SizedBox(
              width: 56.w,
              child: Text(
                personal.name == null ? "" : personal.name!,
                textAlign: TextAlign.start,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                    color: AppColors.chatTitleColor),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              onDelete == null ? null : onDelete!();
            },
            child: SvgPicture.asset(
              'assets/svgs/delete_member_icon.svg',
              // width: 22.w,
              // height: 22.h,
              color: Colors.grey,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}
