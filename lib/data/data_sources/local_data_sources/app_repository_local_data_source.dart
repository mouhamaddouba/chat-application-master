// ignore_for_file: avoid_print
import 'package:hive/hive.dart';

abstract class AppRepositoryLocalDataSource {
  Future<bool> saveAppLanguage(String language);
  Future<String?> getAppLanguageFromLocal();
  Future<bool> changeFontSize(double size);
  Future<double> getPreferredFontSize();
}

class AppRepositoryLocalDataSourceImpl extends AppRepositoryLocalDataSource {
  @override
  Future<String?> getAppLanguageFromLocal() async {
    var languageBox = await Hive.openBox<String>('languages');
    final language = languageBox.get('preferredLanguage');

    if (language == null) {
      return 'en';
    }
    return language;
  }

  @override
  Future<bool> saveAppLanguage(String language) async {
    var languageBox = await Hive.openBox<String>('languages');
    if (languageBox.isEmpty) {
      await languageBox.put('preferredLanguage', language);
      return true;
    }

    await languageBox.clear();
    await languageBox.put('preferredLanguage', language);
    return true;
  }

  @override
  Future<bool> changeFontSize(double size) async {
    var fontSizeBox = await Hive.openBox<double>('fontSize');
    if (fontSizeBox.isEmpty) {
      await fontSizeBox.put('preferredFontSize', size);
      return true;
    }

    await fontSizeBox.clear();
    await fontSizeBox.put('preferredFontSize', size);
    return true;
  }

  @override
  Future<double> getPreferredFontSize() async {
    var fontSizeBox = await Hive.openBox<double>('fontSize');
    final fontSize = fontSizeBox.get('preferredFontSize');

    if (fontSize == null) {
      return 1.1;
    }
    return fontSize;
  }
}
