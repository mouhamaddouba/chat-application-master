import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/common/utilities/show_toast_message.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/update_group_params.dart';
import 'package:chat_application/domain/usecases/update_group.dart';
import 'package:flutter/cupertino.dart';

part 'update_group_state.dart';

class UpdateGroupCubit extends Cubit<UpdateGroupState> {
  UpdateGroup updateGroup;

  UpdateGroupCubit({required this.updateGroup}) : super(UpdateGroupInitial());

  editGroup({
    required BuildContext context,
    required GroupEntity group,
    required List<String> oldAndNewMembers,
    required String? logo,
  }) async {
    emit(UpdateGroupLoading());
    final response = await updateGroup.call(UpdateGroupParams(
        group: group, oldAndNewMembers: oldAndNewMembers, logo: logo));

    response.fold((l) {
      final msg = convertLeftToErrorMessage(context, error: l);
      emit(UpdateGroupError(message: msg));
    }, (r) {
      emit(UpdateGroupSuccessfully());
    });
  }
}
