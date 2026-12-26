import 'package:bloc/bloc.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/usecases/fetch_old_message.dart';
import 'package:chat_application/domain/usecases/get_user_data.dart';
import 'package:chat_application/presentation/cubits/send_offline_events/send_offline_events_cubit.dart';

class UserStatusCubit extends Cubit<List<String>> {
  List<String> onlineUsers = [];
  GetUserData getUserData;
  FetchOldEvents fetchOldEvents;
  SendOfflineEventsCubit sendOfflineEventsCubit;
  UserStatusCubit({
    required this.getUserData,
    required this.fetchOldEvents,
    required this.sendOfflineEventsCubit,
  }) : super([]);

  Future<void> addOnlineUser(String id) async {
    final user = await getUserData.call(NoParams());
    user.fold((l) => null, (userData) {
      if (userData?.id == id) {
        fetchOldEvents.call(NoParams());
        sendOfflineEventsCubit.sendEvents();
      }
    });
    onlineUsers.add(id);
    emit([]);
    emit(onlineUsers);
  }

  void removeOffLineUser(String id) {
    onlineUsers.contains(id) ? onlineUsers.remove(id) : null;
    emit([]);
    emit(onlineUsers);
  }
}
