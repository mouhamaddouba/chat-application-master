import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';
import 'package:chat_application/domain/usecases/fetch_user_chat.dart';
import 'package:chat_application/domain/usecases/get_user_data.dart';
import 'package:chat_application/domain/usecases/save_group_chat.dart';
import 'package:chat_application/domain/usecases/save_personla_chat.dart';
import 'package:flutter/widgets.dart';

part 'fetch_chat_state.dart';

/// The user's group and personal chats, most recent first.
class FetchChatCubit extends Cubit<FetchChatState> {
  final FetchUserChat fetchUserChat;
  final SaveGroupChat saveGroupChat;
  final SavePersonalChat savePersonalChat;
  final GetUserData getUserData;
  List<PersonalEntity> personals = [];
  List<GroupEntity> groups = [];

  FetchChatCubit({
    required this.getUserData,
    required this.fetchUserChat,
    required this.savePersonalChat,
    required this.saveGroupChat,
  }) : super(FetchChatInitial());

  void _publish() => emit(FetchChatSuccessfully(
      groups: List.unmodifiable(groups),
      personals: List.unmodifiable(personals)));

  Future<void> fetchChats({required BuildContext context, bool silent = false}) async {
    if (!silent || state is! FetchChatSuccessfully) emit(FetchChatLoading());
    final chatsResponse = await fetchUserChat.call(NoParams());
    chatsResponse.fold((l) {
      final msg =
          context.mounted ? convertLeftToErrorMessage(context, error: l) : '';
      emit(FetchChatError(message: msg));
    }, (chatList) {
      personals = List.of(chatList.personals);
      groups = List.of(chatList.groups);
      _publish();
    });
  }

  void _touch(List<MessagesEntity> Function() current,
      void Function(List<MessagesEntity>) set, MessagesEntity? last, String text) {
    final list = List.of(current());
    if (last != null) {
      list
        ..clear()
        ..add(last);
    } else if (list.isNotEmpty) {
      list.last.content = text;
    }
    set(list);
  }

  Future<void> addNewNotification(
      {required String chatId,
      required String lastMessage,
      required String? userId,
      MessagesEntity? lastMessageEntity}) async {
    final user = await getUserData.call(NoParams());
    final myId = user.fold((l) => null, (u) => u?.id);
    final fromOther = userId != myId;

    final gi = groups.indexWhere((g) => g.sId == chatId);
    if (gi != -1) {
      final chat = groups[gi];
      if (fromOther) chat.newNotifications = (chat.newNotifications ?? 0) + 1;
      _touch(() => chat.messageList, (l) => chat.messageList = l,
          lastMessageEntity, lastMessage);
      groups
        ..removeAt(gi)
        ..insert(0, chat);
      await saveGroupChat.call(chat);
    }
    final pi = personals.indexWhere((p) => p.sId == chatId);
    if (pi != -1) {
      final chat = personals[pi];
      if (fromOther) chat.newNotifications = (chat.newNotifications ?? 0) + 1;
      _touch(() => chat.messageList, (l) => chat.messageList = l,
          lastMessageEntity, lastMessage);
      personals
        ..removeAt(pi)
        ..insert(0, chat);
      await savePersonalChat.call(chat);
    }
    _publish();
  }

  Future<void> removeNotificationChats({required String chatId}) async {
    for (final g in groups.where((g) => g.sId == chatId)) {
      g.newNotifications = 0;
      await saveGroupChat.call(g);
    }
    for (final p in personals.where((p) => p.sId == chatId)) {
      p.newNotifications = 0;
      await savePersonalChat.call(p);
    }
    _publish();
  }

  Future<void> updateGroupInfo({required GroupEntity group}) async {
    final i = groups.indexWhere((g) => g.sId == group.sId);
    if (i == -1) return;
    final old = groups[i];
    group.newNotifications ??= old.newNotifications;
    if (group.messageList.isEmpty) group.messageList = old.messageList;
    groups[i] = group;
    _publish();
    await saveGroupChat.call(group);
  }

  /// A group made on this device: show it right away.
  void addGroup(GroupEntity group) {
    groups.removeWhere((g) => g.sId == group.sId);
    groups.insert(0, group);
    _publish();
  }
}
