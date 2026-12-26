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
import 'package:flutter/widgets.dart';

part 'fetch_messages_state.dart';

/// The discussions of the open conversation, newest first.
class FetchMessagesCubit extends Cubit<FetchMessagesState> {
  final FetchOldMessages fetchOldMessages;
  final SaveOneMessage saveOneMessage;
  final UpdateMessage discussionEvents;
  final FetchChatCubit fetchChatCubit;
  final FetchArchiveMessagesCubit fetchArchiveMessagesCubit;

  List<MessagesEntity> messages = [];

  /// The chat that is open right now (empty when none).
  String currentChatId = '';

  FetchMessagesCubit({
    required this.fetchOldMessages,
    required this.saveOneMessage,
    required this.discussionEvents,
    required this.fetchChatCubit,
    required this.fetchArchiveMessagesCubit,
  }) : super(FetchMessagesInitial());

  void _publish() =>
      emit(FetchMessagesSuccessfully(messages: List.unmodifiable(messages)));

  Future<void> fetchMessage(
      {required BuildContext context,
      required String chatId,
      required int limit,
      required int offset}) async {
    currentChatId = chatId;
    messages = [];
    emit(FetchMessagesLoading());
    final messagesResponse =
        await fetchOldMessages.call(MessagesParams(chatId, limit, offset));
    if (chatId != currentChatId) return; // the user moved on
    messagesResponse.fold((l) {
      final message =
          context.mounted ? convertLeftToErrorMessage(context, error: l) : '';
      emit(FetchMessagesError(message: message));
    }, (messageList) {
      messages = List.of(messageList);
      _publish();
    });
  }

  void leaveChat() => currentChatId = '';

  MessagesEntity? _find(String id) {
    for (final m in messages) {
      if (m.sId == id) return m;
    }
    return null;
  }

  Future<void> newMessage(MessagesEntity newMessage) async {
    await saveOneMessage.call(newMessage);
    fetchChatCubit.addNewNotification(
        chatId: newMessage.chatId ?? '',
        lastMessage: newMessage.contentType != 'text' &&
                (newMessage.content ?? '').isEmpty
            ? newMessage.fileEntity?.name ?? ''
            : newMessage.content ?? '',
        userId: newMessage.senderEntity?.sId,
        lastMessageEntity: newMessage);
    if (newMessage.chatId != null &&
        newMessage.chatId == currentChatId &&
        _find(newMessage.sId ?? '') == null) {
      messages.insert(0, newMessage);
      _publish();
    }
  }

  Future<void> _update(String messageId, void Function(MessagesEntity m) change) async {
    final message = _find(messageId);
    if (message == null) return;
    change(message);
    _publish();
    await discussionEvents.call(message);
  }

  Future<void> addLike(String messageId, String likeOwnerId) =>
      _update(messageId, (m) {
        if (!m.likesList.contains(likeOwnerId)) {
          m.likesList = [...m.likesList, likeOwnerId];
        }
      });

  Future<void> removeLike(String messageId, String likeOwnerId) =>
      _update(messageId, (m) {
        m.likesList = m.likesList.where((id) => id != likeOwnerId).toList();
      });

  Future<void> addReplay(String messageId, ReplayEntity newReplay) =>
      _update(messageId, (m) {
        if (newReplay.sId != null &&
            m.replyList.any((r) => r.sId == newReplay.sId)) {
          return;
        }
        m.replyList = [...m.replyList, newReplay];
      });

  Future<void> changeMessageStatus(String messageId, String status) async {
    if (status == 'close') {
      fetchArchiveMessagesCubit.removeMessage(messageId: messageId);
    }
    await _update(messageId, (m) => m.status = status);
  }

  Future<void> editMessage(String messageId, String content) =>
      _update(messageId, (m) => m.content = content);
}
