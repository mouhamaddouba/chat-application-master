import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';

class CustomButtonLayout extends StatelessWidget {
  final String title;
  final Color color;
  final Color textColor;
  final double radius;
  final double height;
  final double width;
  final double textSize;
  final Function? onPressed;
  final bool isActive;
  const CustomButtonLayout(
      {Key? key,
      required this.height,
      required this.title,
      this.width = double.infinity,
      this.color = AppColors.cornflowerBlue,
      this.radius = 0,
      this.textSize = 18,
      this.textColor = Colors.white,
      this.isActive = true,
      this.onPressed})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: () {
          onPressed == null
              ? null
              : isActive
                  ? onPressed!()
                  : null;
        },
        style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all(
                isActive ? color : color.withOpacity(0.5)),
            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(radius)))),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
              color: isActive ? textColor : textColor.withOpacity(0.5),
              fontSize: textSize,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
