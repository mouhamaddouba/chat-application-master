import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/presentation/cubits/select_member/select_member_cubit.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MemberListItemWidget extends StatefulWidget {
  final PersonalEntity personal;
  final bool isSelected;
  const MemberListItemWidget(
      {Key? key, required this.personal, this.isSelected = false})
      : super(key: key);

  @override
  State<MemberListItemWidget> createState() => _MemberListItemWidgetState();
}

class _MemberListItemWidgetState extends State<MemberListItemWidget> {
  late SelectMemberCubit selectMemberCubit;

  @override
  void initState() {
    selectMemberCubit = getItInstance<SelectMemberCubit>();
    if (widget.isSelected) {
      selectMemberCubit.selectMember(widget.personal);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectMemberCubit, List<PersonalEntity>>(
        bloc: selectMemberCubit,
        builder: (context, selectedList) {
          return GestureDetector(
            onTap: () {
              selectMemberCubit.selectMember(widget.personal);
            },
            child: Container(
              height: 70.h,
              color: selectedList.contains(widget.personal)
                  ? AppColors.replyBoxColor
                  : AppColors.replyPageBackgroundColor,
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
                        imageUrl: widget.personal.logo ?? '',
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
                  Expanded(
                    child: Text(
                      widget.personal.name ?? '',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                          color: AppColors.chatTitleColor),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Container(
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
                        gradient: selectedList.contains(widget.personal)
                            ? const LinearGradient(
                                colors: [
                                  AppColors.orchid,
                                  AppColors.cornflowerBlue
                                ],
                                begin: FractionalOffset(0.9, 0.0),
                                end: FractionalOffset(0.0, 1.0),
                                stops: [0.0, 1.0])
                            : null,
                        color: selectedList.contains(widget.personal)
                            ? null
                            : AppColors.replyPageBackgroundColor,
                      ),
                      child: selectedList.contains(widget.personal)
                          ? Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: SvgPicture.asset(
                                'assets/svgs/check_icon.svg',
                                color: AppColors.replyPageBackgroundColor,
                                width: 10.w,
                                height: 10.h,
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: SvgPicture.asset(
                                'assets/svgs/check_icon.svg',
                                color: AppColors.shadowSelectItemColor,
                                width: 10.w,
                                height: 10.h,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
  }
}
