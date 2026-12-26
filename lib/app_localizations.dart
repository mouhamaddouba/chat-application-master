import 'dart:convert';

import 'package:chat_application/common/constants/languages.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Strings from assets/languages/<code>.json, with English as the fallback.
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations);

  Map<String, String> _strings = const {};
  Map<String, String> _fallback = const {};

  static Future<Map<String, String>> _read(String code) async {
    final jsonString =
        await rootBundle.loadString('assets/languages/$code.json');
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    return jsonMap.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<bool> load() async {
    _strings = await _read(locale.languageCode);
    _fallback = locale.languageCode == 'en' ? _strings : await _read('en');
    return true;
  }

  String? translate(String key) => _strings[key] ?? _fallback[key];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationDelegate();
}

class _AppLocalizationDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationDelegate();

  @override
  bool isSupported(Locale locale) => Languages.languages
      .map((e) => e.code)
      .contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
