import 'package:bloc/bloc.dart';
import 'package:chat_application/data/models/group_model.dart';
import 'package:chat_application/data/models/message_model.dart';
import 'package:chat_application/data/models/replay_model.dart';
import 'package:chat_application/domain/entities/message_entity.dart';
import 'package:chat_application/domain/entities/replay_entity.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/user_status/user_status_cubit.dart';

import '../../../common/utilities/notification_service.dart';
import '../who_is_the_message/who_is_the_message_cubit.dart';

class SocketListenerCubit extends Cubit<bool> {
  UserStatusCubit userStatusCubit;
  FetchMessagesCubit fetchMessagesCubit;
  FetchChatCubit fetchChatCubit;
  WhoIsTheMessageCubit whoIsTheMessageCubit;
  SocketListenerCubit(
      {required this.userStatusCubit,
      required this.whoIsTheMessageCubit,
      required this.fetchMessagesCubit,
      required this.fetchChatCubit})
      : super(false);

  void receiveEventFromServer(dynamic data) {
    if (data is! Map) return;
    final String type = '${data['type']}';
    if (type == 'newConnection') {
      String userId = data['user']['_id'];
      userStatusCubit.addOnlineUser(userId);
    } else if (type == 'userOffline') {
      String userId = data['userId'];
      userStatusCubit.removeOffLineUser(userId);
    } else if (type == 'newDiscussion') {
      final messageModel = MessageModel.fromJson(data['data']['newDiscussion']);
      MessagesEntity message = messageModel;
      final chatId = data['data']['chat']['_id'];
      final chatType = data['data']['chat']['type'];
      message.chatId ??= chatId;
      fetchMessagesCubit.newMessage(message);
      NotificationService.chatType = chatType;
      NotificationService.newMessage = message;
      whoIsTheMessageCubit.whoIsTheMessageFor(
        senderId: message.senderEntity?.sId ?? '',
        chatId: chatId,
      );
    } else if (type == 'likeDiscussion') {
      final messageId = data['data']['discussionId'];
      final likeOwnerId = data['data']['userId'];
      if (data['data']['type'] == 'like') {
        fetchMessagesCubit.addLike(messageId, likeOwnerId);
      } else {
        fetchMessagesCubit.removeLike(messageId, likeOwnerId);
      }
    } else if (type == 'newReply') {
      final messageId = data['data']['discussionId'];
      ReplayEntity newReplay = ReplayModel.fromJson(data['data']['newReply']);
      fetchMessagesCubit.addReplay(messageId, newReplay);
    } else if (type == 'changeMessageStatus') {
      final messageId = data['data']['discussionId'];
      final status = data['data']['status'];
      fetchMessagesCubit.changeMessageStatus(messageId, status);
    } else if (type == 'editDiscussion') {
      final messageId = data['data']['discussion']['_id'];
      final content = data['data']['discussion']['content'];
      fetchMessagesCubit.editMessage(messageId, content);
    } else if (type == 'removeNewNotifications') {
    } else if (type == 'updateGroup') {
      GroupModel group = GroupModel();
      final groupData = data['data']['chat'];
      group = GroupModel.fromJson(groupData);
      group.membersIds =
          ((data['data']['oldAndNewMembers'] as List?) ?? const [])
              .map((e) => '$e')
              .toList();
      group.logo = data['data']['logo'] ?? group.logo;
      fetchChatCubit.updateGroupInfo(group: group);
    }
  }
}
