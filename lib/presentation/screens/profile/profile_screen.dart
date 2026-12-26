import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/presentation/screens/profile/widgets/profile_circle_user_image_widget.dart';
import 'package:chat_application/presentation/layouts/custom_text_filed_layout.dart';
import 'package:chat_application/presentation/layouts/custom_button_layout.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileScreen extends StatefulWidget {
    final String? profileImage;
  final String? userName;
  const ProfileScreen({Key? key, this.profileImage, this.userName}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
    TextEditingController? nameController;

    @override
  void initState() {
    nameController =
        TextEditingController(text: widget.userName ?? "");
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.cornflowerBlue,
        title: Text(TranslationConstants.profile.t(context)),
      ),
      body: Padding(
        padding: EdgeInsets.only(top: 32.h, left: 32.w, right: 32.w),
        child: SingleChildScrollView(
          child: SizedBox(
            height: MediaQuery.of(context).size.height - 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 ProfileCircleUserImageWidget(image:widget.profileImage??''),
                SizedBox(height: 25.h),
                CustomTextFiledLayout(
                 controller: nameController,
                    label:TranslationConstants.name.t(context)
                  ),
                const Spacer(),
                Center(
                  child: CustomButtonLayout(
                      width: 344.w,
                      height: 48.h,
                      radius: 2,
                      title: TranslationConstants.save.t(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
