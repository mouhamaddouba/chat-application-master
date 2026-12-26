import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/search/search_text_cubit.dart';
import 'package:chat_application/presentation/screens/create_group/create_group_screen.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../common/constants/translation_constants.dart';
import '../../../layouts/no_chats_screen_layout.dart';
import 'group_list_item_widget.dart';

class GroupsScreen extends StatefulWidget {
  final UserEntity user;
  final bool isShareScreen;
  final List<GroupEntity> groupList;
  final MessagesEntity? message;
  final double? fontSize;
  const GroupsScreen({
    Key? key,
    required this.user,
    this.fontSize,
    this.message,
    this.isShareScreen = false,
    this.groupList = const [],
  }) : super(key: key);

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final items = ['Group Info', 'Add Member', 'Archived Discussions'];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<GroupEntity> groupListTest = [];
    return Scaffold(
      floatingActionButton: !widget.isShareScreen
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => CreateGroupScreen(
                            isCrateGroup: true, user: widget.user)));
              },
              backgroundColor: AppColors.cornflowerBlue,
              child: SvgPicture.asset(
                'assets/svgs/add.svg',
                color: Colors.white,
                width: 24.w,
                height: 24.h,
              ),
            )
          : const SizedBox(),
      backgroundColor: AppColors.containerSearchFieldColor,
      body: widget.groupList.isEmpty
          // groupListTest.isEmpty
          ? NoChatsScreen(
              icon: 'assets/svgs/no_group_icon.svg',
              message: TranslationConstants.noGroupFounded.t(context),
            )
          : BlocBuilder<SearchTextCubit, String>(
              builder: (context, searchText) {
                return ListView.builder(
                  itemCount: widget.groupList.length,
                  itemBuilder: (context, index) {
                    return (searchText.isEmpty ||
                            widget.groupList[index].name!
                                .toLowerCase()
                                .contains(searchText.toLowerCase()))
                        ? GroupListItemWidget(
                            fontSize: widget.fontSize,
                            message: widget.message,
                            user: widget.user,
                            group: widget.groupList[index],
                            isShareItem: widget.isShareScreen,
                          )
                        : const SizedBox();
                  },
                );
              },
            ),
    );
  }
}
