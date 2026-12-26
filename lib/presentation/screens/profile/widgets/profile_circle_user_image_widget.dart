import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/common/utilities/choose_file_from_phone.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProfileCircleUserImageWidget extends StatefulWidget {
  final String image;
  const ProfileCircleUserImageWidget({Key? key, required this.image})
      : super(key: key);

  @override
  _ProfileCircleUserImageWidgetState createState() =>
      _ProfileCircleUserImageWidgetState();
}

class _ProfileCircleUserImageWidgetState
    extends State<ProfileCircleUserImageWidget> {
  File? _imageFile;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          SizedBox(
            height: 144.h,
            width: 144.w,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: _imageFile == null
                  ? CachedNetworkImage(
                      imageUrl: widget.image,
                      placeholder: (context, url) => const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(
                          color: AppColors.cornflowerBlue,
                          strokeWidth: 1,
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.white,
                        child: const Icon(
                          Icons.person,
                          size: 50,
                          color: AppColors.hintTextColor,
                        ),
                      ),
                    )
                  // Image.network(widget.image,fit: BoxFit.cover,)
                  : Image.file(
                      _imageFile!,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: 10.w, bottom: 8.h),
            child: SizedBox(
              width: 32.w,
              height: 32.h,
              child: FloatingActionButton(
                onPressed: () async {
                  await chooseFileFromPhone().then((value) {
                    setState(() {
                      _imageFile = value;
                    });
                  });
                },
                backgroundColor: AppColors.orchid,
                child: SvgPicture.asset(
                  'assets/svgs/edit.svg',
                  color: Colors.white,
                  width: 18.w,
                  height: 17.91.h,
                ),
                mini: true,
              ),
            ),
          )
        ],
      ),
    );
  }
}
