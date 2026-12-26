import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../cubits/fetch_members/fetch_members_cubit.dart';
import '../../../layouts/custom_error_layou.dart';
import '../../../layouts/custom_loading_layout.dart';
import '../../../themes/app_colors.dart';

class OldSelectedMembersWidget extends StatelessWidget {
  final List<String>? memberIds;
  const OldSelectedMembersWidget({Key? key, this.memberIds}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    logger.w(memberIds!.length);
    return BlocProvider(
      create: (context) => getItInstance<FetchMembersCubit>()
        ..fetchMembersFromLocalSource(context: context),
      child: BlocBuilder<FetchMembersCubit, FetchMembersState>(
          builder: (context, membersState) {
        if (membersState is FetchMembersLoading) {
          return const CustomLoadingLayout();
        }
        if (membersState is FetchMembersError) {
          return CustomErrorLayout(message: membersState.message);
        }
        if (membersState is FetchMembersSuccessfully) {
          List<PersonalEntity> selectedMembers = [];
          for (int i = 0; i < memberIds!.length; i++) {
            logger.w(memberIds![i]);
            logger.w('.......................');
            for (int j = 0; j < membersState.members.length; j++) {
              logger.e(membersState.members[j].sId);
              if (memberIds![i] == membersState.members[j].sId) {
                selectedMembers.add(membersState.members[j]);
              }
            }
          }
          return SizedBox(
            height: 100,
            child: ListView.builder(
              itemCount: selectedMembers.length,
              itemBuilder: ((context, index) => Container(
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
                              imageUrl: selectedMembers[index].logo ?? '',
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
                              selectedMembers[index].name == null
                                  ? ""
                                  : selectedMembers[index].name!,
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
                            // onDelete == null ? null : onDelete!();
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
                  )),
            ),
          );
        }
        return const SizedBox();
      }),
    );
  }
}
