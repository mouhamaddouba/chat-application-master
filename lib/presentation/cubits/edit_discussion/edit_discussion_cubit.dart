import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/edit_discussion_params.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/usecases/edit_discussion.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:flutter/widgets.dart';

part 'edit_discussion_state.dart';

class EditDiscussionCubit extends Cubit<EditDiscussionState> {
  EditDiscussion editDiscussion;
  FetchMessagesCubit fetchMessagesCubit;
  EditDiscussionCubit({
    required this.editDiscussion,
    required this.fetchMessagesCubit,
  }) : super(EditDiscussionInitial());

  Future<void> editMessage({
    required BuildContext context,
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required String discussionId,
    required String discussionContent,
  }) async {
    emit(EditDiscussionLoading());
    final editDisResponse = await editDiscussion.call(EditDiscussionParams(
        isGroup: isGroup,
        group: group,
        personal: personal,
        discussionId: discussionId,
        discussionContent: discussionContent));
    editDisResponse.fold((l) {
      final errorMsg = convertLeftToErrorMessage(context, error: l);
      emit(EditDiscussionError(message: errorMsg));
    }, (result) {
      fetchMessagesCubit.editMessage(discussionId, discussionContent);
      emit(EditDiscussionSuccessfully());
    });
  }
}
