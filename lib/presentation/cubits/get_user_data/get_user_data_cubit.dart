import 'package:bloc/bloc.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/utilities/convert_left_to_error_message.dart';
import '../../../domain/entities/no_params.dart';
import '../../../domain/usecases/get_user_data.dart';


part 'get_user_data_state.dart';

class GetUserDataCubit extends Cubit<GetUserDataState> {
  final GetUserData getUserData;
  GetUserDataCubit( this.getUserData) : super(GetUserDataInitial());


  Future<void> fetchUserData({
    required BuildContext context,
  }) async {
    emit(GetUserDataStateLoading());
    final userDataResponse =
        await getUserData.call(NoParams());
      userDataResponse.fold((l) {
        final message = convertLeftToErrorMessage(context, error: l);
       emit(GetUserDataStateError(message: message));

      }, (user) {
      if (user == null) {
        emit(GetUserDataStateError(message: ''));
      } else {
        emit(GetUserDataStateSuccessfully(userData: user));
      }
    });
}
}