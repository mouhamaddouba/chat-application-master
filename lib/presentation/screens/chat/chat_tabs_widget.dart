import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../di/git_it.dart';
import '../../cubits/chat_tab/chat_tab_cubit.dart';
import '../../layouts/tab_view_item.dart';
import '../../themes/app_colors.dart';

class ChatTabsWidget extends StatefulWidget {
  const ChatTabsWidget({Key? key}) : super(key: key);

  @override
  State<ChatTabsWidget> createState() => _ChatTabsWidgetState();
}

class _ChatTabsWidgetState extends State<ChatTabsWidget> {
  int personalsNotifyNum = 0;
  int groupsNotifyNum = 0;

  @override
  Widget build(BuildContext context) {
    final tabCubit = getItInstance<ChatTabCubit>();
    return BlocBuilder<ChatTabCubit, int>(
      builder: (context, tabNumber) {
        return Container(
          color: AppColors.screenBackgroundColor,
          child: BlocBuilder<FetchChatCubit, FetchChatState>(
            builder: (context, chatState) {
              if (chatState is FetchChatSuccessfully) {
                groupsNotifyNum = 0;
                personalsNotifyNum = 0;
                for (var element in chatState.groups) {
                  groupsNotifyNum += element.newNotifications!;
                }
                for (var element in chatState.personals) {
                  personalsNotifyNum += element.newNotifications!;
                }
              }
              return Row(
                children: [
                  Expanded(
                    child: TabViewItem(
                      notificationNumber: groupsNotifyNum,
                      title: 'Groups',
                      onTab: () {
                        tabCubit.changeTab(number: 1);
                      },
                      isSelected: tabNumber == 1 ? true : false,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TabViewItem(
                      notificationNumber: personalsNotifyNum,
                      title: 'Individuals',
                      onTab: () {
                        tabCubit.changeTab(number: 0);
                      },
                      isSelected: tabNumber == 0 ? true : false,
                    ),
                  )
                ],
              );
            },
          ),
        );
      },
    );
  }
}
