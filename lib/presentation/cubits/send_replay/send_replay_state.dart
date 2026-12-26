part of 'send_replay_cubit.dart';

@immutable
abstract class SendReplayState {}

class SendReplayInitial extends SendReplayState {}

class SendReplayLoading extends SendReplayState {}

class SendReplayError extends SendReplayState {
  final String message;

  SendReplayError({required this.message});
}

class SendReplaySuccessfully extends SendReplayState {}
