// ignore_for_file: overridden_fields

import 'package:chat_application/domain/entities/offline_enqueue_item.dart';

class OfflineEventsQueueModel extends OfflineEventsQueueEntity {
  @override
  final int? id;
  @override
  final String? type;
  @override
  final String? status;
  @override
  final dynamic data;

  OfflineEventsQueueModel({
    this.id,
    this.type,
    this.status,
    this.data,
  });
}
