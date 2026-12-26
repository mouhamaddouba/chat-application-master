// ignore_for_file: overridden_fields

import 'package:chat_application/domain/entities/offline_enqueue_item.dart';
import 'package:hive/hive.dart';

part 'offline-event_queue_table.g.dart';

@HiveType(typeId: 9)
class OfflineEventsQueueTable extends OfflineEventsQueueEntity {
  @override
  @HiveField(0)
  final int? id;
  @override
  @HiveField(1)
  final String? type;
  @override
  @HiveField(2)
  final String? status;
  @override
  @HiveField(3)
  final dynamic data;

  OfflineEventsQueueTable({
    this.id,
    this.type,
    this.status,
    this.data,
  });
}
