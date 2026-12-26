part of 'fetch_chat_cubit.dart';

@immutable
abstract class FetchChatState {}

class FetchChatInitial extends FetchChatState {}

class FetchChatLoading extends FetchChatState {}

class FetchChatError extends FetchChatState {
  final String message;

  FetchChatError({required this.message});
}

class FetchChatSuccessfully extends FetchChatState {
  final List<PersonalEntity> personals;
  final List<GroupEntity> groups;
  FetchChatSuccessfully({required this.personals, required this.groups});
}
