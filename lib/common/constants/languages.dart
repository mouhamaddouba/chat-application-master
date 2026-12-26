import 'package:chat_application/domain/entities/language_entity.dart';

class Languages {
   Languages._();

  static List <LanguageEntity> languages = [
     LanguageEntity(code: 'en', value: 'English'),
     LanguageEntity(code: 'ar', value: 'arabic'),
     LanguageEntity(code: 'ja', value: 'Japan'),
  ];
}
