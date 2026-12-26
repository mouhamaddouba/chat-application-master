import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/presentation/cubits/change_status/change_status_cubit.dart';
import 'package:chat_application/presentation/layouts/rounded_button.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../cubits/archive_discussion/archive_discussion_cubit.dart';

class ArchiveDiscussionItemWidget extends StatefulWidget {
  final String discussionId;
  final ArchiveDiscussionCubit archiveCubit;
  final bool isGroup;
  final GroupEntity? group;
  final PersonalEntity? personal;
  const ArchiveDiscussionItemWidget(
      {Key? key,
      required this.discussionId,
      required this.archiveCubit,
      required this.group,
      required this.personal,
      required this.isGroup})
      : super(key: key);
  @override
  State<ArchiveDiscussionItemWidget> createState() =>
      _ArchiveDiscussionItemWidgetState();
}

class _ArchiveDiscussionItemWidgetState
    extends State<ArchiveDiscussionItemWidget>
    with SingleTickerProviderStateMixin {
  late Animation<double> animation;
  late AnimationController controller;
  bool isHide = false;
  late ChangeStatusCubit changeStatusCubit;

  @override
  void initState() {
    super.initState();
    changeStatusCubit = getItInstance<ChangeStatusCubit>();
    controller =
        AnimationController(duration: const Duration(seconds: 5), vsync: this);
    animation = Tween<double>(begin: 400, end: 0).animate(controller)
      ..addListener(() {
        setState(() {});
      });
    controller.forward().whenComplete(() {
      setState(() {
        isHide = true;
        //TODO: write request to archive a discussion
        changeStatusCubit.changeStatus(
          context: context,
          isGroup: widget.isGroup,
          group: widget.group,
          personal: widget.personal,
          status: 'archive',
          discussionId: widget.discussionId,
        );
      });
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return isHide
        ? const SizedBox()
        : Container(
            height: 110,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
            decoration: BoxDecoration(
              color: AppColors.writeDiscussionBoxColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                        text: 'This Discussion was Archived you can find it in',
                        style: TextStyle(
                            color: AppColors.discussionTextColor,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500),
                        children: const <TextSpan>[
                          TextSpan(
                              text: ' Archived Discussions',
                              style: TextStyle(fontWeight: FontWeight.bold))
                        ]),
                  ),
                ),
                const SizedBox(height: 6),
                RoundedButton(
                  color: AppColors.orchid,
                  title: 'Undo',
                  width: 75,
                  height: 30,
                  textSize: 12,
                  onTab: () {
                    //controller.stop();
                    widget.archiveCubit.undo(id: widget.discussionId);
                  },
                ),
                const Spacer(),
                Divider(
                  height: 2,
                  thickness: 4,
                  endIndent: animation.value,
                  color: AppColors.orchid,
                )
              ],
            ),
          );
  }
}
