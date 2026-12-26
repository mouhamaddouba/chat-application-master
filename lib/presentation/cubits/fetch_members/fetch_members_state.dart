part of 'fetch_members_cubit.dart';

@immutable
abstract class FetchMembersState {}

class FetchMembersInitial extends FetchMembersState {}

class FetchMembersLoading extends FetchMembersState {}

class FetchMembersError extends FetchMembersState {
  final String message;

  FetchMembersError({required this.message});
}

class FetchMembersSuccessfully extends FetchMembersState {
  final List<PersonalEntity> members;

  FetchMembersSuccessfully({required this.members});
}
