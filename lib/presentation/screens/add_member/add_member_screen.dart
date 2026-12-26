import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/presentation/cubits/search/search_text_cubit.dart';
import 'package:chat_application/presentation/cubits/select_member/select_member_cubit.dart';
import 'package:chat_application/presentation/layouts/search_box_layout.dart';
import 'package:chat_application/presentation/screens/add_member/widget/member_list_item_widget.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../cubits/fetch_members/fetch_members_cubit.dart';
import '../../layouts/custom_error_layou.dart';
import '../../layouts/custom_loading_layout.dart';
import '../../layouts/select_members_button.dart';

class AddMemberScreen extends StatefulWidget {
  final List<PersonalEntity> members;
  const AddMemberScreen({Key? key, this.members = const []}) : super(key: key);

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  bool isSearchFocused = true;
  TextEditingController searchTextEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final searchCubit = BlocProvider.of<SearchTextCubit>(context);
    return BlocProvider(
      create: (context) => getItInstance<FetchMembersCubit>()
        ..fetchMembersFromLocalSource(context: context),
      child: Scaffold(
        backgroundColor: AppColors.screenBackgroundColor,
        appBar: AppBar(
          backgroundColor: AppColors.cornflowerBlue,
          title: Text(
            'Add a Member',
            style: TextStyle(fontSize: 16.sp),
          ),
        ),
        body: BlocBuilder<SearchTextCubit, String>(
            builder: (context, searchText) {
          return SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Column(
              children: [
                isSearchFocused
                    ? SearchBoxLayout(
                        hint: TranslationConstants.searchInMembers.t(context),
                        margin: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 8),
                        onChange: (value) {
                          searchCubit.onSearchTextChanged(value);
                        },
                      )
                    : const SizedBox(),
                BlocBuilder<FetchMembersCubit, FetchMembersState>(
                  builder: (context, membersState) {
                    if (membersState is FetchMembersLoading) {
                      return const CustomLoadingLayout();
                    }
                    if (membersState is FetchMembersError) {
                      return CustomErrorLayout(message: membersState.message);
                    }
                    if (membersState is FetchMembersSuccessfully) {
                      return Expanded(
                        child: ListView.builder(
                          itemCount: membersState.members.length,
                          //  padding: EdgeInsets.only(top: 10.h, bottom: 100.h),
                          itemBuilder: (context, index) {
                            return (searchText.isEmpty ||
                                    membersState.members[index].name!
                                        .toLowerCase()
                                        .contains(searchText.toLowerCase()))
                                ? MemberListItemWidget(
                                    personal: membersState.members[index],
                                    isSelected: widget.members
                                        .map((e) => e.userDataEntity?.sId)
                                        .toList()
                                        .contains(membersState.members[index]
                                            .userDataEntity?.sId),
                                  )
                                : const SizedBox();
                          },
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
                BlocBuilder<SelectMemberCubit, List<PersonalEntity>>(
                  builder: (context, members) {
                    return SelectMemberButton(
                      isActive: true,
                      onTab: () {
                        Navigator.pop(context, members);
                      },
                    );
                  },
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
