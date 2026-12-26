import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/change_message_status_params.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/usecases/change_message_status.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:flutter/widgets.dart';

part 'change_status_state.dart';

class ChangeStatusCubit extends Cubit<ChangeStatusState> {
  ChangeMessageStatus changeMessageStatus;
  FetchMessagesCubit fetchMessagesCubit;
  ChangeStatusCubit({
    required this.changeMessageStatus,
    required this.fetchMessagesCubit,
  }) : super(ChangeStatusInitial());

  Future<void> changeStatus(
      {required BuildContext context,
      required bool isGroup,
      GroupEntity? group,
      PersonalEntity? personal,
      required String status,
      required String discussionId}) async {
    final isStateChanged = await changeMessageStatus.call(
      ChangeMessageStatusParams(
        isGroup: isGroup,
        group: group,
        personal: personal,
        status: status,
        discussionId: discussionId,
      ),
    );
    isStateChanged.fold((l) {
      final errorMsg = convertLeftToErrorMessage(context, error: l);
      emit(ChangeStatusError(message: errorMsg));
    }, (r) {
      fetchMessagesCubit.changeMessageStatus(discussionId, status);
      emit(ChangeStatusSuccessfully());
    });
  }
}
