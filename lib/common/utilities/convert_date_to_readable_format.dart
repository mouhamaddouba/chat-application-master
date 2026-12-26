import 'package:intl/intl.dart';

/// Parses the server's ISO dates ("2022-04-25T15:06:46Z").
DateTime? parseServerDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}

/// Short, friendly time for lists: "14:05", "Yesterday", "Mon", "12 Apr".
String friendlyTime(String? raw, String locale,
    {String yesterday = 'Yesterday'}) {
  final date = parseServerDate(raw);
  if (date == null) return '';
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return DateFormat.Hm(locale).format(date);
  if (diff == 1) return yesterday;
  if (diff < 7) return DateFormat.E(locale).format(date);
  if (date.year == now.year) return DateFormat.MMMd(locale).format(date);
  return DateFormat.yMMMd(locale).format(date);
}

/// Old helper kept for compatibility: "04-25/15:06".
String convertDateToReadableFormat(String replayDate) {
  final date = parseServerDate(replayDate);
  if (date == null) return '';
  return DateFormat('MM-dd/HH:mm').format(date);
}
