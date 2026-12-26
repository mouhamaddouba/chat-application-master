import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/main.dart';
import 'package:chat_application/presentation/screens/add_member/add_member_screen.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'create_group_member_item_widget.dart';

class AddNewMemberWidget extends StatefulWidget {
  final Function? onGetMembers;
  final List<PersonalEntity> initMembers;
  const AddNewMemberWidget(
      {Key? key, this.onGetMembers, this.initMembers = const []})
      : super(key: key);

  @override
  State<AddNewMemberWidget> createState() => _AddNewMemberWidgetState();
}

class _AddNewMemberWidgetState extends State<AddNewMemberWidget> {
  List<PersonalEntity> members = [];

  @override
  void initState() {
    logger.w(widget.initMembers.length);
    members = widget.initMembers;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 25.h),
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 24.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                TranslationConstants.members.t(context),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddMemberScreen(
                        members: members,
                      ),
                    ),
                  );
                  setState(() {
                    members = result;
                    widget.onGetMembers == null
                        ? null
                        : widget.onGetMembers!(members);
                  });
                },
                child: Material(
                  elevation: 3,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(11.04),
                    width: 42.w,
                    height: 42.h,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.screenBackgroundColor),
                    child: SvgPicture.asset(
                      'assets/svgs/add.svg',
                      width: 19.14.w,
                      height: 19.14.h,
                      color: AppColors.archivedColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Column(
            children: [
              for (int i = 0; i < members.length; i++)
                CreateGroupMemberItemWidget(
                  personal: members[i],
                  onDelete: () {
                    setState(() {
                      members.removeAt(i);
                      widget.onGetMembers == null
                          ? null
                          : widget.onGetMembers!(members);
                    });
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
