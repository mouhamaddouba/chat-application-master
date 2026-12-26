import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/like_message_params.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/usecases/like_message.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:flutter/widgets.dart';

part 'like_message_state.dart';

class LikeMessageCubit extends Cubit<LikeMessageState> {
  LikeMessage likeMessage;
  FetchMessagesCubit fetchMessagesCubit;
  LikeMessageCubit({
    required this.likeMessage,
    required this.fetchMessagesCubit,
  }) : super(LikeMessageInitial());

  Future<void> addLikeToMessage(
      {required BuildContext context,
      required bool isGroup,
      required GroupEntity group,
      required PersonalEntity personal,
      required String type,
      required String discussionId,
      required String userId}) async {
    emit(LikeMessageLoading());
    final isLikeAdded = await likeMessage.call(
      LikeMessageParams(
        isGroup: isGroup,
        personal: personal,
        group: group,
        type: type,
        discussionId: discussionId,
      ),
    );
    isLikeAdded.fold((l) {
      final errorMsg = convertLeftToErrorMessage(context, error: l);
      emit(LikeMessageError(message: errorMsg));
    }, (r) {
      ///TODO: add like to the screen
      if (type == 'like') {
        fetchMessagesCubit.addLike(
          discussionId,
          userId,
        );
      } else {
        fetchMessagesCubit.removeLike(
          discussionId,
          userId,
        );
      }

      emit(LikeMessageSuccessfully(type: type));
    });
  }
}
