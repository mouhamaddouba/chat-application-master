part of 'fetch_archive_messages_cubit.dart';

@immutable
abstract class FetchArchiveMessagesState {}

class FetchArchiveMessagesInitial extends FetchArchiveMessagesState {}

class FetchArchivedMessagesLoading extends FetchArchiveMessagesState {}

class FetchArchivedMessagesError extends FetchArchiveMessagesState {
  final String message;

  FetchArchivedMessagesError({required this.message});
}

class FetchArchivedMessagesSuccessfully extends FetchArchiveMessagesState {
  final List<MessagesEntity> archivedMessages;

  FetchArchivedMessagesSuccessfully({required this.archivedMessages});
}