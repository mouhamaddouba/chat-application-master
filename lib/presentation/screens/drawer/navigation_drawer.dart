import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/common/utilities/show_simple_dialog.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/app_start/app_start_cubit.dart';
import 'package:chat_application/presentation/screens/drawer/navigation_drawer_header.dart';
import 'package:chat_application/presentation/screens/profile/profile_screen.dart';
import 'package:chat_application/presentation/screens/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NavigationDrawer extends StatelessWidget {
  final UserEntity userData;
  const NavigationDrawer({Key? key, required this.userData}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final logOutCubit = getItInstance<AppStartCubit>();
    return SafeArea(
      child: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NavigationDrawerHeader(
              profileImage: userData.image ?? '',
              userName: userData.name ?? '',
            ),
            SizedBox(height: 30.h),
            ListTile(
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ProfileScreen(
                            profileImage: userData.image ?? '',
                            userName: userData.name ?? '')));
              },
              leading: SvgPicture.asset('assets/svgs/Profile.svg'),
              title: Text(TranslationConstants.profile.t(context)),
            ),
            ListTile(
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SettingsScreen()));
              },
              leading: SvgPicture.asset('assets/svgs/Settings.svg'),
              title: Text(TranslationConstants.settings.t(context)),
            ),
            ListTile(
              onTap: () {
                showSimpleDialog(
                    context: context,
                    okCallBack: () {
                      logOutCubit.logout(context);
                      Navigator.pop(context);
                    });
                // Navigator.pushReplacement(
                //     context,
                //     MaterialPageRoute(
                //         builder: (context) => const LoginScreen()));
              },
              leading: SvgPicture.asset('assets/svgs/Sign_Out.svg'),
              title: Text(TranslationConstants.singOut.t(context)),
            )
          ],
        ),
      ),
    );
  }
}
