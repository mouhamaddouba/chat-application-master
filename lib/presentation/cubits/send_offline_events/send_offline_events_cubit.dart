import 'package:bloc/bloc.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/usecases/send_offline_events.dart';
import 'package:flutter/widgets.dart';

part 'send_offline_events_state.dart';

class SendOfflineEventsCubit extends Cubit<SendOfflineEventsState> {
  SendOfflineEvents sendOfflineEvents;
  SendOfflineEventsCubit({required this.sendOfflineEvents})
      : super(SendOfflineEventsInitial());

  Future<void> sendEvents() async {
    emit(SendOfflineEventsLoading());
    final response = await sendOfflineEvents.call(NoParams());
    response.fold((l) {
      // final msg = convertLeftToErrorMessage(context, error: l);
      // emit(SendOfflineEventsError(message: msg));
    }, (r) {
      emit(SendOfflineEventsSuccessfully());
    });
  }
}
