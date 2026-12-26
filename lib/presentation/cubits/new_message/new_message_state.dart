part of 'new_message_cubit.dart';

@immutable
abstract class NewMessageState {}

class NewMessageInitial extends NewMessageState {}

class NewMessageLoading extends NewMessageState {}

class NewMessageSuccessfully extends NewMessageState {}

class NewMessageError extends NewMessageState {
  final String message;

  NewMessageError({required this.message});
}
