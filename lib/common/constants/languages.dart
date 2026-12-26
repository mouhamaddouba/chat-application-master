import 'package:chat_application/domain/entities/language_entity.dart';

class Languages {
   Languages._();

  static List <LanguageEntity> languages = [
     LanguageEntity(code: 'ar', value: 'العربية'),
     LanguageEntity(code: 'en', value: 'English'),
     LanguageEntity(code: 'ja', value: '日本語'),
  ];
}
