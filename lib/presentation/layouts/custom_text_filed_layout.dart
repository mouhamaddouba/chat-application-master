import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';

class CustomTextFiledLayout extends StatelessWidget {
  final String label;
  final String? text;
  final Function? onChange;
  final TextEditingController? controller;
  final bool isEnable;
  const CustomTextFiledLayout(
      {Key? key,
      this.label = '',
     this.text,
      this.onChange,
      this.controller,
      this.isEnable = true})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      enabled: isEnable,
      controller: controller,
      style: const TextStyle(fontSize: 16),
      onChanged: (value) {
        onChange == null ? null : onChange!();
      },
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
        focusColor: AppColors.orchid,
        enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.orchid)),
        focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.orchid)),
      ),
    );
  }
}
