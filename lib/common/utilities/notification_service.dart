import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/get_user_data/get_user_data_cubit.dart';
import 'package:chat_application/presentation/screens/chat/chat_screen.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path/path.dart';

import '../../main.dart';

class NotificationService {
  static MessagesEntity? newMessage;
  static String? chatType;
  static int i = 0;
  static int channelId = 0;
  static String? senderId;
  static List message = [];
  static GetUserDataCubit getUserDataCubit = getItInstance<GetUserDataCubit>();

  static Future<void> notificationPlay(BuildContext context) async {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    void selectNotification(String? payload) async {
      if (payload != null) {
        debugPrint('notification payload: $payload');
      }
      i = 0;
      await flutterLocalNotificationsPlugin.cancel(channelId);
      //    await Navigator.push(
      //   context,
      //   MaterialPageRoute<void>(builder: (context) => ChatScreen(user:user??UserEntity())),
      // );
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('telework_chat_icon');
    IOSInitializationSettings initializationSettingsIOS =
        const IOSInitializationSettings();
    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    await flutterLocalNotificationsPlugin.initialize(initializationSettings,
        onSelectNotification: selectNotification);

    AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      newMessage?.senderEntity?.sId ?? '',
      'chat app channel name',
      channelDescription: 'chat app channel description',
      importance: Importance.max,
      priority: Priority.high,
      icon: 'telework_chat_icon',
      color: AppColors.cornflowerBlue,
      channelShowBadge: true,
      sound: const RawResourceAndroidNotificationSound('outside_chat'),
      ticker: 'ticker',
    );
    NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(
      senderId == newMessage?.senderEntity?.sId ? i - 1 : i,
      newMessage?.senderEntity?.name,
      // ignore: unnecessary_brace_in_string_interps
      '${newMessage?.content}',
      platformChannelSpecifics,
    );

    senderId = newMessage?.senderEntity?.sId ?? '';
    channelId = i;
    message.add(newMessage?.content);
  }
}
