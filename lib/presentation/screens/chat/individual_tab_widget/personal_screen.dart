import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/search/search_text_cubit.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../common/constants/translation_constants.dart';
import '../../../layouts/no_chats_screen_layout.dart';
import 'personal_list_item_widget.dart';

class PersonalsScreen extends StatelessWidget {
  final UserEntity user;
  final MessagesEntity? message;
  final bool isShareScreen;
  final List<PersonalEntity> personalsList;
  final double? fontSize;
  const PersonalsScreen({
    Key? key,
    required this.user,
    this.message,
    this.fontSize,
    this.isShareScreen = false,
    this.personalsList = const [],
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      body: //personalsListTest.isEmpty
          personalsList.isEmpty
              ? NoChatsScreen(
                  icon: 'assets/svgs/no_personal_icon.svg',
                  message: TranslationConstants.noIndividualsFounded.t(context),
                )
              : BlocBuilder<SearchTextCubit, String>(
                  builder: (context, searchText) {
                    return ListView.builder(
                      itemCount: personalsList.length,
                      itemBuilder: (context, index) {
                        return (searchText.isEmpty ||
                                (personalsList[index].name ?? '')
                                    .toLowerCase()
                                    .contains(searchText.toLowerCase()))
                            ? PersonalListItemWidget(
                                fontSize: fontSize,
                                user: user,
                                message: message,
                                personal: personalsList[index],
                                isSharedItem: isShareScreen)
                            : const SizedBox();
                      },
                    );
                  },
                ),
    );
  }
}
