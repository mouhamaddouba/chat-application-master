import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/presentation/layouts/custom_button_layout.dart';
import 'package:chat_application/presentation/screens/settings/widgets/font_setting_list_widget.dart';
import 'package:chat_application/presentation/screens/settings/widgets/languages_setting_list_widget.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.cornflowerBlue,
        title: Text(TranslationConstants.settings.t(context)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              TranslationConstants.fontSize.t(context),
              style: const TextStyle(
                  color: Color(0xFF46425D),
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
            SizedBox(
              height: 5.h,
            ),
            const FontSettingListWidget(),
            SizedBox(
              height: 30.h,
            ),
            Text(
              TranslationConstants.appLanguage.t(context),
              style: const TextStyle(
                  color: Color(0xFF46425D),
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
            SizedBox(
              height: 5.h,
            ),
            const LanguagesSettingListWidget(),
         
          ],
        ),
      ),
    );
  }
}
