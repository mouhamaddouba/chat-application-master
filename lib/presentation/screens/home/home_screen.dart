import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/screens/chat/chat_screen.dart';
import 'package:chat_application/presentation/screens/drawer/navigation_drawer.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/get_user_data/get_user_data_cubit.dart';
import '../../layouts/custom_error_layou.dart';
import '../../layouts/custom_loading_layout.dart';

class HomeScreen extends StatelessWidget {
  final UserEntity user;
  const HomeScreen({Key? key, required this.user}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getItInstance<GetUserDataCubit>()..fetchUserData(context: context),
      child: Scaffold(
        backgroundColor: AppColors.screenBackgroundColor,
        drawer: BlocBuilder<GetUserDataCubit, GetUserDataState>(
            builder: (context, userDataState) {
          if (userDataState is GetUserDataStateLoading) {
            return const CustomLoadingLayout();
          }
          if (userDataState is GetUserDataStateError) {
            return CustomErrorLayout(message: userDataState.message);
          }
          if (userDataState is GetUserDataStateSuccessfully) {
            return NavigationDrawer(
              userData: userDataState.userData,
            );
          }
          return const SizedBox();
        }),
        body: ChatScreen(user: user),
      ),
    );
  }
}
