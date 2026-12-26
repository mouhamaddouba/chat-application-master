part of 'app_start_cubit.dart';

@immutable
abstract class AppStartState {}

class AppStartInitial extends AppStartState {}

class AppStartLoading extends AppStartState {}

class AppStartAuthenticated extends AppStartState {
  final UserEntity user;

  AppStartAuthenticated({required this.user});
}

class AppStartUnAuthenticated extends AppStartState {}

class AppStartError extends AppStartState {
  final String message;

  AppStartError({required this.message});
}
