part of 'send_offline_events_cubit.dart';

@immutable
abstract class SendOfflineEventsState {}

class SendOfflineEventsInitial extends SendOfflineEventsState {}

class SendOfflineEventsLoading extends SendOfflineEventsState {}

class SendOfflineEventsError extends SendOfflineEventsState {
  final String message;

  SendOfflineEventsError({required this.message});
}

class SendOfflineEventsSuccessfully extends SendOfflineEventsState {}
