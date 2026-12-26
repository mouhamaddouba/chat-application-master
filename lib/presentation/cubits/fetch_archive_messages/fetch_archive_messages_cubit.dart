import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/show_toast_message.dart';
import 'package:material_ui/material_ui.dart';
import '../../../common/utilities/convert_left_to_error_message.dart';
import '../../../domain/entities/message_entity.dart';
import '../../../domain/entities/messages_params.dart';
import '../../../domain/usecases/fetch_archive_messages.dart';

part 'fetch_archive_messages_state.dart';

class FetchArchiveMessagesCubit extends Cubit<FetchArchiveMessagesState> {
  final FetchArchivedMessages fetchArchivedMessages;
  List<MessagesEntity> messages = [];
  FetchArchiveMessagesCubit(this.fetchArchivedMessages)
      : super(FetchArchiveMessagesInitial());

  Future<void> fetchArchiveMessages({
    required BuildContext context,
    required String chatId,
    required int limit,
    required int offset,
  }) async {
    emit(FetchArchivedMessagesLoading());
    final messagesResponse =
        await fetchArchivedMessages.call(MessagesParams(chatId, limit, offset));
    messagesResponse.fold((l) {
      final message = convertLeftToErrorMessage(context, error: l);
      emit(FetchArchivedMessagesError(message: message));
    }, (archivedMessageList) {
      messages = archivedMessageList;
      emit(FetchArchivedMessagesSuccessfully(archivedMessages: messages));
    });
  }

  void removeMessage({required String messageId}) {
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].sId == messageId) {
        messages.removeAt(i);
        showToastMessage(message: 'message restored successfully');
      }
    }
    emit(FetchArchiveMessagesInitial());
    emit(FetchArchivedMessagesSuccessfully(archivedMessages: messages));
  }
}
