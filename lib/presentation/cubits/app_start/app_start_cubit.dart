import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/domain/usecases/close_connection.dart';
import 'package:chat_application/domain/usecases/get_token.dart';
import 'package:chat_application/domain/usecases/get_user_data.dart';
import 'package:chat_application/domain/usecases/user_logout.dart';
import 'package:material_ui/material_ui.dart';

part 'app_start_state.dart';

class AppStartCubit extends Cubit<AppStartState> {
  GetToken getToken;
  GetUserData getUserData;
  UserLogout userLogout;
  CloseConnection closeConnection;
  AppStartCubit({
    required this.getToken,
    required this.userLogout,
    required this.getUserData,
    required this.closeConnection,
  }) : super(AppStartInitial());

  Future<void> start(BuildContext context) async {
    emit(AppStartLoading());
    final userToken = await getToken.call(NoParams());
    userToken.fold((l) {
      final errorMessage = convertLeftToErrorMessage(context, error: l);
      emit(AppStartError(message: errorMessage));
    }, (token) async {
      if (token == null) {
        emit(AppStartUnAuthenticated());
      } else {
        final user = await getUserData.call(NoParams());
        user.fold((l) {
          final message = convertLeftToErrorMessage(context, error: l);
          emit(AppStartError(message: message));
        }, (user) {
          if (user == null) {
            emit(AppStartUnAuthenticated());
          } else {
            emit(AppStartAuthenticated(user: user));
          }
        });
      }
    });
  }

  Future<void> logout(BuildContext context) async {
    closeConnection.call(NoParams());
    await userLogout.call(NoParams());
    emit(AppStartUnAuthenticated());
  }
}
