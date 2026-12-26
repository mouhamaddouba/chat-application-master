part of 'share_message_cubit.dart';

@immutable
abstract class ShareMessageState {}

class ShareMessageInitial extends ShareMessageState {}

class ShareMessageLoading extends ShareMessageState {}

class ShareMessageError extends ShareMessageState {
  final String message;

  ShareMessageError({required this.message});
}

class ShareMessageSuccessfully extends ShareMessageState {}
