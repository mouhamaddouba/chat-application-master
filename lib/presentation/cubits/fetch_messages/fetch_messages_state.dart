part of 'fetch_messages_cubit.dart';

@immutable
abstract class FetchMessagesState {}

class FetchMessagesInitial extends FetchMessagesState {}

class FetchMessagesLoading extends FetchMessagesState {}

class FetchMessagesError extends FetchMessagesState {
  final String message;

  FetchMessagesError({required this.message});
}

class FetchMessagesSuccessfully extends FetchMessagesState {
  final List<MessagesEntity> messages;

  FetchMessagesSuccessfully({required this.messages});
}
