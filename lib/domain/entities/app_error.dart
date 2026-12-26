import 'package:equatable/equatable.dart';

class AppError extends Equatable {
  final ErrorType errorType;
  const AppError({required this.errorType});
  @override
  List<Object> get props => [errorType];
}

enum ErrorType {
  api,
  socket,
  network,
  database,
  unauthorised,
  loginError,
}
