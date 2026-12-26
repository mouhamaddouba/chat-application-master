import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/add_new_message_params.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/usecases/add_new_message.dart';
import 'package:chat_application/domain/usecases/get_user_data.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:flutter/widgets.dart';

part 'new_message_state.dart';

class NewMessageCubit extends Cubit<NewMessageState> {
  AddNewMessage addNewMessage;
  FetchMessagesCubit fetchMessagesCubit;
  GetUserData getUserData;
  NewMessageCubit({
    required this.fetchMessagesCubit,
    required this.getUserData,
    required this.addNewMessage,
  }) : super(NewMessageInitial());

  Future<void> addMessage({
    required BuildContext context,
    required bool isGroup,
    required GroupEntity group,
    required PersonalEntity personal,
    required String content,
    FileEntity? file,
  }) async {
    emit(NewMessageLoading());
    final response = await addNewMessage.call(AddNewMessageParams(
        isGroup: isGroup,
        group: group,
        personal: personal,
        content: content,
        file: file));
    response.fold((l) {
      final msg =
          context.mounted ? convertLeftToErrorMessage(context, error: l) : '';
      emit(NewMessageError(message: msg));
    }, (r) {
      emit(NewMessageSuccessfully());
    });
  }
}
