import 'package:material_ui/material_ui.dart';

import 'show_toast_message.dart';

/// Kept for old call sites: shows the same calm toast.
void showSnackBarMessage(BuildContext context, String error, {Color? color}) {
  showToastMessage(message: error, color: color ?? const Color(0xFFE0525E));
}
