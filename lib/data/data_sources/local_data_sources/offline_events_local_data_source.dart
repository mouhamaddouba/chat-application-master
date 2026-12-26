import 'package:chat_application/data/core/unathorised_exception.dart';
import 'package:chat_application/data/tables/offline-event_queue/offline-event_queue_table.dart';
import 'package:hive/hive.dart';
import '../../../main.dart';

abstract class OfflineEventsLocalDataSource {
  Future<List<OfflineEventsQueueTable>?> getAllOfflineEvents();
  Future<bool> storeEvent({required OfflineEventsQueueTable event});
  Future<bool> deleteEvent({required int id});
  Future<int> getEventCount();
}

class OfflineEventsLocalDataSourceImpl extends OfflineEventsLocalDataSource {
  // ignore: prefer_typing_uninitialized_variables
  var offlineEventsBox;

  @override
  Future<bool> deleteEvent({required int id}) async {
    try {
      offlineEventsBox = await Hive.openBox('offlineEventsBox');
      await offlineEventsBox.delete(id);
      logger.i('Delete Event have id ${id.toString()} Successfully from Local');
      return true;
    } catch (e) {
      logger.e('Delete Event Failure from Local');
      throw DeleteOfflineEventsException();
    }
  }

  @override
  Future<bool> storeEvent({required OfflineEventsQueueTable event}) async {
    try {
      offlineEventsBox = await Hive.openBox('offlineEventsBox');
      await offlineEventsBox.put(event.id, event);
      logger.i('Save Event of Type ${event.type} Successfully in Local');
      return true;
    } catch (e) {
      logger.e('Save Event Failure in Local');
      throw SaveOfflineEventsException();
    }
  }

  @override
  Future<int> getEventCount() async {
    offlineEventsBox = await Hive.openBox('offlineEventsBox');
    return offlineEventsBox.length;
  }

  @override
  Future<List<OfflineEventsQueueTable>?> getAllOfflineEvents() async {
    try {
      offlineEventsBox = await Hive.openBox('offlineEventsBox');
      if (offlineEventsBox.isNotEmpty) {
        final allMessage =
            offlineEventsBox.values.toList().cast<OfflineEventsQueueTable>();
        logger.i('Get All Events Successfully from Local');
        return allMessage;
      } else {
        logger.w('There is no Events in Local');
        return [];
      }
    } catch (e) {
      logger.e('Get All Events Failure from Local');
      throw GetAllMessagesChatException();
    }
  }
}
