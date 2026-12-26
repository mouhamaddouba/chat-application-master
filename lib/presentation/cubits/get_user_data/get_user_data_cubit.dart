import 'package:bloc/bloc.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../common/utilities/convert_left_to_error_message.dart';
import '../../../domain/entities/no_params.dart';
import '../../../domain/usecases/get_user_data.dart';


part 'get_user_data_state.dart';

class GetUserDataCubit extends Cubit<GetUserDataState> {
  final GetUserData getUserData;
  GetUserDataCubit( this.getUserData) : super(GetUserDataInitial());


  fetchUserData({
    required BuildContext context,
  }) async {
    emit(GetUserDataStateLoading());
    final userDataResponse =
        await getUserData.call(NoParams());
      userDataResponse.fold((l) {
        final message = convertLeftToErrorMessage(context, error: l);
       GetUserDataStateError(message: message);

      }, (user) {
      emit(GetUserDataStateSuccessfully(userData: user!));
    });
}
}