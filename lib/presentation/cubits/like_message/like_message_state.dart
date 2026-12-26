part of 'like_message_cubit.dart';

@immutable
abstract class LikeMessageState {}

class LikeMessageInitial extends LikeMessageState {}

class LikeMessageLoading extends LikeMessageState {}

class LikeMessageError extends LikeMessageState {
  final String message;

  LikeMessageError({required this.message});
}

class LikeMessageSuccessfully extends LikeMessageState {
  final String type;

  LikeMessageSuccessfully({required this.type});
}
