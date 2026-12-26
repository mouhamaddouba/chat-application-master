import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/common/utilities/show_snack_bar_message.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/usecases/close_connection.dart';
import 'package:chat_application/domain/usecases/new_connection.dart';
import 'package:flutter/widgets.dart';

class SocketConnectionCubit extends Cubit<bool> {
  NewConnection newConnection;
  CloseConnection closeConnection;

  SocketConnectionCubit(
      {required this.newConnection, required this.closeConnection})
      : super(false);

  Future<void> connect({required BuildContext context}) async {
    final response = await newConnection.call(NoParams());
    response.fold((l) {
      final msg = convertLeftToErrorMessage(context, error: l);
      showSnackBarMessage(context, msg);
    }, (connectionStatus) {
      emit(connectionStatus);
    });
  }

  Future<void> disConnect({required BuildContext context}) async {
    final response = await closeConnection.call(NoParams());
    response.fold((l) {
      final msg = convertLeftToErrorMessage(context, error: l);
      showSnackBarMessage(context, msg);
    }, (connectionStatus) {
      emit(connectionStatus);
    });
  }
}
