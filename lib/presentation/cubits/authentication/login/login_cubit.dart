import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/domain/entities/user_params.dart';
import 'package:chat_application/domain/usecases/fetch_old_message.dart';
import 'package:chat_application/domain/usecases/get_user_data.dart';
import 'package:chat_application/domain/usecases/new_connection.dart';
import 'package:chat_application/domain/usecases/user_login.dart';
import 'package:chat_application/presentation/cubits/app_start/app_start_cubit.dart';
import 'package:material_ui/material_ui.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  UserLogin userLogin;
  NewConnection newConnection;
  FetchOldEvents fetchOldEvents;
  GetUserData getUserData;
  LoginCubit({
    required this.userLogin,
    required this.newConnection,
    required this.fetchOldEvents,
    required this.getUserData,
  }) : super(LoginInitial());

  Future<void> login(
      {required BuildContext context,
      required String email,
      required String password}) async {
    emit(LoginLoading());
    final response =
        await userLogin.call(UserParams(email: email, password: password));
    response.fold((l) {
      String errorMsg = convertLeftToErrorMessage(context, error: l);
      emit(LoginError(errorMessage: errorMsg));
    }, (r) async {
      final user = await getUserData.call(NoParams());
      user.fold((l) {
        final message = convertLeftToErrorMessage(context, error: l);
        AppStartError(message: message);
      }, (r) {
        newConnection.call(NoParams());
        fetchOldEvents.call(NoParams());
      });
      emit(LoginSuccessfully(user: r));
    });
  }
}
