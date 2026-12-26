import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/messages_params.dart';
import 'package:chat_application/domain/entities/replay_entity.dart';
import 'package:chat_application/domain/usecases/update_message.dart';
import 'package:chat_application/domain/usecases/fetch_old_messages.dart';
import 'package:chat_application/domain/usecases/save_one_message.dart';
import 'package:chat_application/presentation/cubits/fetch_archive_messages/fetch_archive_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:flutter/cupertino.dart';

part 'fetch_messages_state.dart';

class FetchMessagesCubit extends Cubit<FetchMessagesState> {
  final FetchOldMessages fetchOldMessages;
  final SaveOneMessage saveOneMessage;
  final UpdateMessage discussionEvents;
  final FetchChatCubit fetchChatCubit;

  final FetchArchiveMessagesCubit fetchArchiveMessagesCubit;
  List<MessagesEntity> messages = [];
  late MessagesEntity messageEntity;
  FetchMessagesCubit({
    required this.fetchOldMessages,
    required this.saveOneMessage,
    required this.discussionEvents,
    required this.fetchChatCubit,
    required this.fetchArchiveMessagesCubit,
  }) : super(FetchMessagesInitial());

  fetchMessage(
      {required BuildContext context,
      required String chatId,
      required int limit,
      required int offset}) async {
    emit(FetchMessagesLoading());
    final messagesResponse =
        await fetchOldMessages.call(MessagesParams(chatId, limit, offset));
    messagesResponse.fold((l) {
      final message = convertLeftToErrorMessage(context, error: l);
      emit(FetchMessagesError(message: message));
    }, (messageList) {
      messages = messageList;
      emit(FetchMessagesSuccessfully(messages: messages));
    });
  }

  newMessage(MessagesEntity newMessage) async {
    //TODO: remove id if the id founded
    await saveOneMessage.call(newMessage);
    fetchChatCubit.addNewNotification(
        chatId: newMessage.chatId ?? '',
        lastMessage: newMessage.contentType != 'text'
            ? newMessage.fileEntity?.name ?? ''
            : newMessage.content ?? '',
        userId: newMessage.senderEntity?.sId);
    if (newMessage.chatId == messages.first.chatId) {
      messages.insert(0, newMessage);
      emit(FetchMessagesInitial());
      emit(FetchMessagesSuccessfully(messages: messages));
    }
  }

  addLike(String messageId, String likeOwnerId) async {
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].sId == messageId) {
        messages[i].likesList.add(likeOwnerId);
        messageEntity = messages[i];
      }
    }
    await discussionEvents.call(messageEntity);
    emit(FetchMessagesInitial());
    emit(FetchMessagesSuccessfully(messages: messages));
  }

  removeLike(String messageId, String likeOwnerId) async {
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].sId == messageId) {
        messages[i].likesList.remove(likeOwnerId);
        messageEntity = messages[i];
      }
    }
    await discussionEvents.call(messageEntity);
    emit(FetchMessagesInitial());
    emit(FetchMessagesSuccessfully(messages: messages));
  }

  addReplay(String messageId, ReplayEntity newReplay) async {
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].sId == messageId) {
        messages[i].replyList.add(newReplay);
        messageEntity = messages[i];
        await discussionEvents.call(messageEntity);
      }
    }
    emit(FetchMessagesInitial());
    emit(FetchMessagesSuccessfully(messages: messages));
  }

  changeMessageStatus(String messageId, String status) async {
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].sId == messageId) {
        messages[i].status = status;
        messageEntity = messages[i];
        await discussionEvents.call(messageEntity);
      }
    }
    if (status == 'close') {
      fetchArchiveMessagesCubit.removeMessage(messageId: messageId);
    }
    emit(FetchMessagesInitial());
    emit(FetchMessagesSuccessfully(messages: messages));
  }

  editMessage(String messageId, String content) async {
    for (int i = 0; i < messages.length; i++) {
      if (messages[i].sId == messageId) {
        messages[i].content = content;
        messageEntity = messages[i];
      }
    }
    await discussionEvents.call(messageEntity);
    emit(FetchMessagesInitial());
    emit(FetchMessagesSuccessfully(messages: messages));
  }
}
