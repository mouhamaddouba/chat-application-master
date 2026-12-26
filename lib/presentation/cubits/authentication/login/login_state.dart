part of 'login_cubit.dart';

@immutable
abstract class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccessfully extends LoginState {
  final UserEntity user;

  LoginSuccessfully({required this.user});
}

class LoginError extends LoginState {
  final String errorMessage;

  LoginError({required this.errorMessage});
}
