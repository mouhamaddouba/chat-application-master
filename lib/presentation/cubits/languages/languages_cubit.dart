import 'package:chat_application/common/constants/languages.dart';
import 'package:chat_application/domain/entities/language_entity.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/usecases/change_language.dart';
import 'package:chat_application/domain/usecases/get_preferred_language.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bloc/bloc.dart';

class LanguageCubit extends Cubit<Locale> {
  final GetPreferredLanguage getPreferredLanguage;
  final ChangeLanguage updateLanguage;

  LanguageCubit({
    required this.getPreferredLanguage,
    required this.updateLanguage,
  }) : super(
          Locale(Languages.languages[0].code),
        );

  Future<void> toggleLanguage(LanguageEntity language) async {
    await updateLanguage(language.code);
    loadPreferredLanguage();
  }

  void loadPreferredLanguage() async {
    final response = await getPreferredLanguage(NoParams());
    emit(response.fold(
      (l) => Locale(Languages.languages[0].code),
      (r) => Locale(r!),
    ));
  }
}
