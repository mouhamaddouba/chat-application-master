import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../main.dart';
import '../../../cubits/get_id_discussion/cubit/get_id_discussion_cubit.dart';

class DiscussionBottomSheetOptionsWidget extends StatelessWidget {
  final String idDisc;
  final GetIdDiscussionCubit getIdDiscCubit;
  final String messageContentType;
  const DiscussionBottomSheetOptionsWidget(
      {Key? key,
      required this.idDisc,
      required this.getIdDiscCubit,
      required this.messageContentType})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: (messageContentType == 'image' || messageContentType == 'file')
          ? 150.h
          : 235.h,
      width: double.infinity,
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.only(top: 16.h),
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24), topRight: Radius.circular(24))),
        child: Column(
          children: [
            (messageContentType == 'image' || messageContentType == 'file')
                ? const SizedBox()
                : ListTile(
                    onTap: () {
                      getIdDiscCubit.onGetIdDiscussion(idDisc);
                      Navigator.pop(context);
                    },
                    leading: SvgPicture.asset(
                      'assets/svgs/edit_discussion.svg',
                      // color: AppColors.discussionTextColor,
                      width: 20.w,
                      height: 20.h,
                    ),
                    title: const Text('Edit Discussion')),
            ListTile(
              onTap: () {
                Navigator.pop(context);
              },
              leading: SvgPicture.asset(
                'assets/svgs/shura_icon.svg',
                color: AppColors.discussionShuraLinkedColor,
                width: 20.w,
                height: 20.h,
              ),
              title: const Text(
                'Link Discussion with Shura',
                style: TextStyle(color: AppColors.discussionShuraLinkedColor),
              ),
            ),
            ListTile(
              onTap: () {
                Navigator.pop(context);
              },
              leading: SvgPicture.asset(
                'assets/svgs/baitoko_icon.svg',
                color: AppColors.discussionBaitokoLinkedColor,
                width: 20.w,
                height: 20.h,
              ),
              title: const Text(
                'Link Discussion with Baitoko',
                style: TextStyle(color: AppColors.discussionBaitokoLinkedColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
