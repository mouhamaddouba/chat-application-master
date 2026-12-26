import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_application/common/utilities/choose_file_from_phone.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreateGroupHeaderWidget extends StatefulWidget {
  final Function? onChoseFile;
  final String? networkImage;
  const CreateGroupHeaderWidget({Key? key, this.onChoseFile, this.networkImage})
      : super(key: key);

  @override
  State<CreateGroupHeaderWidget> createState() =>
      _CreateGroupHeaderWidgetState();
}

class _CreateGroupHeaderWidgetState extends State<CreateGroupHeaderWidget> {
  File? _imageFile;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260.h,
      width: 460.w,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            colors: [AppColors.orchid, AppColors.cornflowerBlue],
            begin: FractionalOffset(0.9, 0.0),
            end: FractionalOffset(0.0, 1.0),
            stops: [0.0, 1.0]),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: 50.h, right: 15.w, left: 15.w),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: SvgPicture.asset(
                  'assets/svgs/arraw_back.svg',
                  width: 25.w,
                  height: 25.h,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  await chooseFileFromPhone().then((value) {
                    setState(() {
                      _imageFile = value!;
                    });
                  });

                  widget.onChoseFile == null
                      ? null
                      : widget.onChoseFile!(_imageFile);
                },
                child: SvgPicture.asset(
                  'assets/svgs/edit.svg',
                  width: 22.w,
                  height: 22.h,
                  color: Colors.white,
                ),
              ),
            ]),
            SizedBox(height: 10.h),
            _imageFile == null
                ? widget.networkImage == null
                    ? Image.asset(
                        'assets/images/new_group.png',
                        width: 140.w,
                        height: 90.h,
                        fit: BoxFit.cover,
                      )
                    : CachedNetworkImage(
                        width: 140.w,
                        height: 140.h,
                        fit: BoxFit.cover,
                        imageUrl: widget.networkImage ?? '',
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
                : ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: Image.file(
                      _imageFile!,
                      width: 140.w,
                      height: 140.h,
                      fit: BoxFit.cover,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
