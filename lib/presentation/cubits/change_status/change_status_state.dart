part of 'change_status_cubit.dart';

abstract class ChangeStatusState {}

class ChangeStatusInitial extends ChangeStatusState {}

class ChangeStatusLoading extends ChangeStatusState {}

class ChangeStatusError extends ChangeStatusState {
  final String message;

  ChangeStatusError({required this.message});
}

class ChangeStatusSuccessfully extends ChangeStatusState {}
