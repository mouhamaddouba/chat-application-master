import 'package:url_launcher/url_launcher.dart';

/// Opens an attachment in the system viewer or the browser.
Future<bool> openAttachment(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
    return false;
  }
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
