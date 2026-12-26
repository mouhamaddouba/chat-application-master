part of 'update_group_cubit.dart';

@immutable
abstract class UpdateGroupState {}

class UpdateGroupInitial extends UpdateGroupState {}

class UpdateGroupLoading extends UpdateGroupState {}

class UpdateGroupError extends UpdateGroupState {
  final String message;

  UpdateGroupError({required this.message});
}

class UpdateGroupSuccessfully extends UpdateGroupState {}
