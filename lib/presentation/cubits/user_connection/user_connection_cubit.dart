import 'package:bloc/bloc.dart';
import 'package:chat_application/domain/usecases/fetch_old_message.dart';
import '../../../domain/entities/no_params.dart';
import '../../../domain/usecases/close_connection.dart';
import '../../../domain/usecases/new_connection.dart';

class UserConnectionCubit extends Cubit<bool> {
  NewConnection newConnection;
  FetchOldEvents fetchOldEvents;
  CloseConnection closeConnection;

  UserConnectionCubit(
      {required this.closeConnection,
      required this.fetchOldEvents,
      required this.newConnection})
      : super(false);

  void connection() {
    newConnection.call(NoParams());
  }

  void disConnection() {
    closeConnection.call(NoParams());
  }
}
