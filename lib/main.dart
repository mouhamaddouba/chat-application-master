import 'package:chat_application/chat_app.dart';
import 'package:chat_application/data/tables/offline-event_queue/offline-event_queue_table.dart';
import 'package:chat_application/data/tables/user_table.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'data/tables/files/file_table.dart';
import 'data/tables/groups/group_table.dart';
import 'data/tables/message/message_table.dart';
import 'data/tables/personal/personal_table.dart';
import 'data/tables/replay/replay_table.dart';
import 'data/tables/sender/sender_table.dart';
import 'data/tables/user_info/user_info_table.dart';

final logger = getItInstance<Logger>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await init();

  ///empty comment
  final appDocumentDir = await path_provider.getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);
  Hive.registerAdapter(UserTableAdapter());
  Hive.registerAdapter(UserInfoTableAdapter());
  Hive.registerAdapter(PersonalTableAdapter());
  Hive.registerAdapter(SenderTableAdapter());
  Hive.registerAdapter(ReplyTableAdapter());
  Hive.registerAdapter(GroupTableAdapter());
  Hive.registerAdapter(MessagesTableAdapter());
  Hive.registerAdapter(FileTableAdapter());
  Hive.registerAdapter(OfflineEventsQueueTableAdapter());
  runApp(const ChatApp());
  //new text comment
}
