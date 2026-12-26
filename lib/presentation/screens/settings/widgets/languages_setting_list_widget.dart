import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/language_entity.dart';
import 'package:chat_application/presentation/screens/settings/widgets/setting_box_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/constants/languages.dart';
import '../../../cubits/languages/languages_cubit.dart';

class LanguagesSettingListWidget extends StatelessWidget {
  const LanguagesSettingListWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final langCubit = getItInstance<LanguageCubit>();
    return BlocBuilder<LanguageCubit,Locale>(
      builder: (context, langCode) {
        return Container(
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE8EEEB), width: 1),
          ),
          child: Flex(
            direction: Axis.horizontal,
            children: [
              SettingBoxItemWidget(
                title: 'English',
                textScale: 1.1,
                leftBorder: false,
                rightBorder: false,
                btnSelected: langCode.languageCode == Languages.languages[0].code
                        ? true
                        : false,
                        onTab: () async{
                          langCubit.toggleLanguage(LanguageEntity(code:Languages.languages[0].code ,
                          value:Languages.languages[0].value ));
                        },
              ),
               SettingBoxItemWidget(
                title: 'عربي',
                textScale: 1.2,
                leftBorder: true,
                rightBorder: true,
                btnSelected:  langCode.languageCode == Languages.languages[1].code
                          ? true
                          : false,
                     onTab: () async{
                   LanguageEntity languageEntity=LanguageEntity(code:Languages.languages[1].code ,
                          value:Languages.languages[1].value );
                          langCubit.toggleLanguage(languageEntity);
                     },     
              ),
              SettingBoxItemWidget(
                title: '日本語',
                textScale: 1.4,
                leftBorder: false,
                rightBorder: false,
                btnSelected:  langCode.languageCode == Languages.languages[2].code
                          ? true
                          : false,
                           onTab: () async{
                          LanguageEntity languageEntity=LanguageEntity(code:Languages.languages[2].code ,
                          value:Languages.languages[2].value );
                          langCubit.toggleLanguage(languageEntity);
                        },
              ),
            ],
          ),
        );
      },
    );
  }
}
