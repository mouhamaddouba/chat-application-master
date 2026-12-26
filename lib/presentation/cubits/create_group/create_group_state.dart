part of 'create_group_cubit.dart';

@immutable
abstract class CreateGroupState {}

class CreateGroupInitial extends CreateGroupState {}

class CreateGroupLoading extends CreateGroupState {}

class CreateGroupError extends CreateGroupState {
  final String message;

  CreateGroupError({required this.message});
}

class CreateGroupSuccessfully extends CreateGroupState {
  final GroupEntity group;

  CreateGroupSuccessfully({required this.group});
}
