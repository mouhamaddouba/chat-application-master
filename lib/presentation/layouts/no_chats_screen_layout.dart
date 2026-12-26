import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../themes/app_colors.dart';

class NoChatsScreen extends StatelessWidget {
  final String icon;
  final String message;
  const NoChatsScreen({Key? key, required this.icon, required this.message})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(icon,
          width: 250,
          height: 250,
          color: AppColors.hintTextColor,
         ),
         const SizedBox(height: 10,),
          Text(message,style: const TextStyle(
            fontSize: 16,
            color: AppColors.hintTextColor,
          ),)
        ],
      ),
    );
  }
}