// ignore_for_file: avoid_print

import 'dart:io';
import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/common/utilities/show_snack_bar_message.dart';
import 'package:chat_application/common/utilities/show_toast_message.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/create_group/create_group_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_members/fetch_members_cubit.dart';
import 'package:chat_application/presentation/cubits/select_member/select_member_cubit.dart';
import 'package:chat_application/presentation/layouts/custom_text_filed_layout.dart';
import 'package:chat_application/presentation/screens/conversation/conversation_screen.dart';
import 'package:chat_application/presentation/screens/create_group/widget/add_new_member_widget.dart';
import 'package:chat_application/presentation/screens/create_group/widget/create_group_button_widget.dart';
import 'package:chat_application/presentation/screens/create_group/widget/create_group_header_widget.dart';
import 'package:chat_application/presentation/screens/create_group/widget/update_group_button_widget.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../cubits/update_group/update_group_cubit.dart';

class CreateGroupScreen extends StatefulWidget {
  final UserEntity user;
  final bool isCrateGroup;
  final GroupEntity? group;

  const CreateGroupScreen({
    Key? key,
    required this.user,
    this.isCrateGroup = false,
    this.group,
  }) : super(key: key);

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  late CreateGroupCubit createGroupCubit;
  late SelectMemberCubit selectMemberCubit;
  late UpdateGroupCubit updateGroupInfoCubit;
  late FetchMembersCubit fetchMembersCubit;
  TextEditingController nameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  File? _imageFile;
  List<String> newMembersIds = [];

  updateGroupInfo() {
    updateGroupInfoCubit.editGroup(
        context: context,
        group: GroupEntity(
            sId: widget.group!.sId,
            createdDate: widget.group!.createdDate,
            newNotifications: widget.group!.newNotifications,
            type: widget.group!.type,
            name: nameController.text,
            membersIds: widget.group?.membersIds ?? [],
            description: descriptionController.text,
            logo: widget.group?.logo,
            messageList: widget.group!.messageList),
        oldAndNewMembers: selectMemberCubit.members
            .map((e) => e.userDataEntity?.sId ?? '')
            .toList(),
        logo: _imageFile == null ? null : _imageFile?.path ?? '');
  }

  initGroupData() {
    if (!widget.isCrateGroup) {
      nameController = TextEditingController(text: widget.group?.name ?? '');
      descriptionController =
          TextEditingController(text: widget.group?.description ?? '');
    }
  }

  @override
  void initState() {
    initGroupData();
    fetchMembersCubit = getItInstance<FetchMembersCubit>();
    createGroupCubit = getItInstance<CreateGroupCubit>();
    selectMemberCubit = getItInstance<SelectMemberCubit>();
    updateGroupInfoCubit = getItInstance<UpdateGroupCubit>();
    selectMemberCubit.members.clear();
    super.initState();
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => createGroupCubit,
        ),
        BlocProvider(
          create: (context) => updateGroupInfoCubit,
        ),
        BlocProvider(
          create: (context) =>
              fetchMembersCubit..fetchMembersFromLocalSource(context: context),
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.screenBackgroundColor,
        body: SingleChildScrollView(
          child: SizedBox(
            child: Column(
              children: [
                CreateGroupHeaderWidget(
                  networkImage: widget.isCrateGroup ? null : widget.group?.logo,
                  onChoseFile: (imageFile) async {
                    setState(() {
                      _imageFile = imageFile;
                    });
                  },
                ),
                Padding(
                  padding: EdgeInsets.only(top: 16.h, right: 24.w, left: 24.w),
                  child: CustomTextFiledLayout(
                      isEnable: true,
                      controller: nameController,
                      label: TranslationConstants.groupName.t(context)),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 16.h, right: 24.w, left: 24.w),
                  child: CustomTextFiledLayout(
                      isEnable: true,
                      //widget.isCrateGroup,
                      controller: descriptionController,
                      label: TranslationConstants.groupDescription.t(context)),
                ),
                BlocBuilder<FetchMembersCubit, FetchMembersState>(
                  builder: (context, state) {
                    if (state is FetchMembersSuccessfully) {
                      return AddNewMemberWidget(
                        initMembers: state.members
                            .where((element) =>
                                widget.group?.membersIds
                                    .contains(element.userDataEntity?.sId) ??
                                false)
                            .toList(),
                        onGetMembers: (members) {
                          // setState(() {
                          //   membersData = members;
                          // });
                        },
                      );
                    }
                    return const SizedBox();
                  },
                ),
                widget.isCrateGroup
                    ? const SizedBox()
                    : Column(
                        children: [
                          BlocListener<UpdateGroupCubit, UpdateGroupState>(
                            listener: (context, state) {
                              if (state is UpdateGroupSuccessfully) {
                                showToastMessage(
                                    message: 'group updated successfully');
                                Navigator.pop(context);
                              }
                            },
                            child: UpdateGroupButtonWidget(
                              isActive: true,
                              title: TranslationConstants.save.t(context),
                              isUpdate: true,
                              onPressed: () async {
                                updateGroupInfo();
                                //Navigator.pop(context);
                              },
                            ),
                          ),
                          UpdateGroupButtonWidget(
                            isActive: true,
                            title: TranslationConstants.leave.t(context),
                            isUpdate: false,
                            onPressed: () {},
                          )
                        ],
                      ),
                // const Spacer(),
                widget.isCrateGroup
                    ? BlocConsumer<CreateGroupCubit, CreateGroupState>(
                        listener: (context, state) {
                          if (state is CreateGroupSuccessfully) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                settings: const RouteSettings(name: 'ConversationScreen'),
                                builder: (context) => ConversationScreen(
                                  user: widget.user,
                                  name: state.group.name,
                                  image: state.group.logo,
                                  isGroup: true,
                                  group: state.group,
                                ),
                              ),
                            );
                          } else if (state is CreateGroupError) {
                            showSnackBarMessage(context, state.message);
                          }
                        },
                        builder: (context, state) {
                          return BlocBuilder<SelectMemberCubit,
                              List<PersonalEntity>>(
                            builder: (context, selectedMembers) {
                              return CreateGroupButtonWidget(
                                isActive: true,
                                isLoading: state is CreateGroupLoading,
                                onPressed: () async {
                                  if (nameController.text != '' &&
                                      descriptionController.text != '') {
                                    await createGroupCubit.createNewGroup(
                                      context: context,
                                      groupName: nameController.text,
                                      descriptionName:
                                          descriptionController.text,
                                      membersIds: selectedMembers
                                          .map((e) =>
                                              e.userDataEntity?.sId ?? '')
                                          .toList(),
                                      groupLogo: _imageFile == null
                                          ? ''
                                          : _imageFile!.path,
                                    );
                                  } else {
                                    showSnackBarMessage(context,
                                        'enter the name and the desc info');
                                  }
                                },
                              );
                            },
                          );
                        },
                      )
                    : const SizedBox(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
