import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/common/utilities/show_toast_message.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/entities/share_discussion_params.dart';
import 'package:chat_application/domain/usecases/share_discussion.dart';
import 'package:material_ui/material_ui.dart';

part 'share_message_state.dart';

class ShareMessageCubit extends Cubit<ShareMessageState> {
  ShareDiscussion shareDiscussion;
  ShareMessageCubit({
    required this.shareDiscussion,
  }) : super(ShareMessageInitial());

  Future<void> shareMessage({
    required BuildContext context,
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required MessagesEntity messages,
    FileEntity? file,
  }) async {
    emit(ShareMessageLoading());
    final response = await shareDiscussion.call(ShareDiscussionParams(
        isGroup: isGroup,
        group: group,
        personal: personal,
        messages: messages,
        file: file));

    response.fold((l) {
      final msg = convertLeftToErrorMessage(context, error: l);
      emit(ShareMessageError(message: msg));
    }, (r) {
      showToastMessage(
          message:
              'message shared to ${isGroup ? group.name : personal.name} successfully :)');
      emit(ShareMessageSuccessfully());
    });
  }
}
