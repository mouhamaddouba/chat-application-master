import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/presentation/cubits/font/font_cubit.dart';
import 'package:chat_application/presentation/screens/settings/widgets/setting_box_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FontSettingListWidget extends StatelessWidget {
  const FontSettingListWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final fontCubit = getItInstance<FontCubit>();
    return BlocBuilder<FontCubit, double>(
      builder: (context, fontSize) {
        return Container(
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE8EEEB), width: 1),
          ),
          child: Flex(
            direction: Axis.horizontal,
            children: [
              SettingBoxItemWidget(
                title: TranslationConstants.textSmall.t(context),
                textScale: 1.1,
                leftBorder: false,
                rightBorder: false,
                btnSelected: fontSize == 1.1 ? true : false,
                onTab: () async {
                fontCubit.onChangeFontSize(1.1);
                },
              ),
              SettingBoxItemWidget(
                title: TranslationConstants.textMedium.t(context),
                textScale: 1.2,
                leftBorder: true,
                rightBorder: true,
                btnSelected: fontSize == 1.2 ? true : false,
                onTab: () async {
                  fontCubit.onChangeFontSize(1.2);
                  
                },
              ),
              SettingBoxItemWidget(
                title: TranslationConstants.textLarge.t(context),
                textScale: 1.4,
                leftBorder: false,
                rightBorder: false,
                btnSelected: fontSize == 1.4 ? true : false,
                onTab: () async {
                  fontCubit.onChangeFontSize(1.4);
                },
              ),
            ],
          ),
        );
      },
    );
  
  }
}
