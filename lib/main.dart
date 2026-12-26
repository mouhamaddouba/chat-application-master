import 'package:chat_application/chat_app.dart';
import 'package:chat_application/data/tables/offline-event_queue/offline-event_queue_table.dart';
import 'package:chat_application/data/tables/user_table.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

import 'data/tables/files/file_table.dart';
import 'data/tables/groups/group_table.dart';
import 'data/tables/message/message_table.dart';
import 'data/tables/personal/personal_table.dart';
import 'data/tables/replay/replay_table.dart';
import 'data/tables/sender/sender_table.dart';
import 'data/tables/user_info/user_info_table.dart';

Logger get logger => getItInstance<Logger>();

/// Opens Hive (IndexedDB on the web, app documents elsewhere) and registers
/// the table adapters. Safe to call more than once.
Future<void> initStorage() async {
  await Hive.initFlutter();
  registerTableAdapters();
}

void registerTableAdapters() {
  void register<T>(TypeAdapter<T> adapter) {
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter<T>(adapter);
    }
  }

  register(UserTableAdapter());
  register(UserInfoTableAdapter());
  register(PersonalTableAdapter());
  register(SenderTableAdapter());
  register(ReplyTableAdapter());
  register(GroupTableAdapter());
  register(MessagesTableAdapter());
  register(FileTableAdapter());
  register(OfflineEventsQueueTableAdapter());
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initStorage();
  await init();
  runApp(const ChatApp());
}
