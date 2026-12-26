import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/usecases/remove_new_notifications.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:flutter/widgets.dart';

class RemoveNewNotificationsCubit extends Cubit<bool> {
  RemoveNewNotifications removeNewNotifications;
  FetchChatCubit fetchChatCubit;
  RemoveNewNotificationsCubit({
    required this.removeNewNotifications,
    required this.fetchChatCubit,
  }) : super(false);

  Future<void> removeNotification(
      {required String chatId, required BuildContext context}) async {
    final isEventSent = await removeNewNotifications.call(chatId);
    fetchChatCubit.removeNotificationChats(chatId: chatId);
    isEventSent.fold((l) {
      final msg = convertLeftToErrorMessage(context, error: l);
      print(msg);
      return false;
    }, (r) {
      return r;
    });
  }
}
