import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../main.dart';

/// Shows a system notification for a new discussion from someone else.
class NotificationService {
  NotificationService._();

  static MessagesEntity? newMessage;
  static String? chatType;
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static int _nextId = 0;

  static Future<void> _init() async {
    if (_ready) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('telework_chat_icon'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings: settings);
    _ready = true;
  }

  /// [context] is kept for old call sites and is not used.
  static Future<void> notificationPlay([BuildContext? context]) async {
    final message = newMessage;
    if (message == null || kIsWeb) return;
    try {
      await _init();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'discussions',
          'Discussions',
          channelDescription: 'New discussions in your chats',
          importance: Importance.max,
          priority: Priority.high,
          icon: 'telework_chat_icon',
          color: Color(0xFF5B5BD6),
          channelShowBadge: true,
          sound: RawResourceAndroidNotificationSound('outside_chat'),
        ),
        iOS: DarwinNotificationDetails(),
      );
      final body = (message.content ?? '').isNotEmpty
          ? message.content
          : message.fileEntity?.name;
      await _plugin.show(
        id: _nextId++ % 1000,
        title: message.senderEntity?.name,
        body: body,
        notificationDetails: details,
      );
    } catch (e) {
      logger.w('Notification failed: $e');
    }
  }
}
