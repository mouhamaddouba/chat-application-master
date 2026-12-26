import 'package:material_ui/material_ui.dart';
import '../../app_localizations.dart';

extension StringExtension on String {
  /// Translates this key; falls back to English, then to the key itself.
  String t(BuildContext context) =>
      AppLocalizations.of(context)?.translate(this) ?? this;
}
