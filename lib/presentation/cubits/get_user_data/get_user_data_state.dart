part of 'get_user_data_cubit.dart';

@immutable
abstract class GetUserDataState {}
class GetUserDataInitial extends GetUserDataState {}


class GetUserDataStateLoading extends GetUserDataState {}

class GetUserDataStateError extends GetUserDataState {
  final String message;

   GetUserDataStateError({required this.message});
}

class GetUserDataStateSuccessfully extends GetUserDataState {
  final UserEntity userData;

  GetUserDataStateSuccessfully({required this.userData});
}
