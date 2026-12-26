import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/new_replay_params.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/usecases/new_replay.dart';
import 'package:flutter/widgets.dart';

part 'send_replay_state.dart';

class SendReplayCubit extends Cubit<SendReplayState> {
  NewReplay newReplay;
  SendReplayCubit({required this.newReplay}) : super(SendReplayInitial());

  Future<void> sendReplay({
    required BuildContext context,
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required String content,
    required String discussionId,
    String? contentType,
    FileEntity? file,
  }) async {
    emit(SendReplayLoading());
    final response = await newReplay.call(NewReplayParams(
      discussionId: discussionId,
      isGroup: isGroup,
      content: content,
      group: group,
      file: file,
      personal: personal,
    ));

    response.fold((l) {
      final msg = convertLeftToErrorMessage(context, error: l);
      emit(SendReplayError(message: msg));
    }, (r) {
      emit(SendReplaySuccessfully());
    });
  }
}
