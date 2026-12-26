import 'package:chat_application/presentation/cubits/appearance/appearance_cubit.dart';
import 'package:chat_application/data/core/app_config.dart';
import 'package:chat_application/data/mock/in_app_mock_server.dart';
import 'package:chat_application/data/core/api_client.dart';
import 'package:chat_application/data/core/network_info.dart';
import 'package:chat_application/data/core/socket_client.dart';
import 'package:chat_application/data/data_sources/local_data_sources/authentication_local_data_source.dart';
import 'package:chat_application/data/data_sources/local_data_sources/chat_local_data_source.dart';
import 'package:chat_application/data/data_sources/local_data_sources/message_local_data_source.dart';
import 'package:chat_application/data/data_sources/local_data_sources/offline_events_local_data_source.dart';
import 'package:chat_application/data/data_sources/remote_data_sources/authentication_remote_data_source.dart';
import 'package:chat_application/data/data_sources/remote_data_sources/chat_remote_data_source.dart';
import 'package:chat_application/data/data_sources/remote_data_sources/socket_data_source.dart';
import 'package:chat_application/data/repositories/authentication_repository_impl.dart';
import 'package:chat_application/data/repositories/chat_repository_impl.dart';
import 'package:chat_application/data/repositories/socket_repository_impl.dart';
import 'package:chat_application/domain/repositories/authentication_repository.dart';
import 'package:chat_application/domain/repositories/chat_repository.dart';
import 'package:chat_application/domain/repositories/socket_repository.dart';
import 'package:chat_application/domain/usecases/add_new_message.dart';
import 'package:chat_application/domain/usecases/change_language.dart';
import 'package:chat_application/domain/usecases/change_message_status.dart';
import 'package:chat_application/domain/usecases/close_connection.dart';
import 'package:chat_application/domain/usecases/create_group.dart';
import 'package:chat_application/domain/usecases/edit_discussion.dart';
import 'package:chat_application/domain/usecases/fetch_archive_messages.dart';
import 'package:chat_application/domain/usecases/fetch_members.dart';
import 'package:chat_application/domain/usecases/fetch_old_message.dart';
import 'package:chat_application/domain/usecases/fetch_old_messages.dart';
import 'package:chat_application/domain/usecases/fetch_user_chat.dart';
import 'package:chat_application/domain/usecases/get_preferred_language.dart';
import 'package:chat_application/domain/usecases/get_token.dart';
import 'package:chat_application/domain/usecases/get_user_data.dart';
import 'package:chat_application/domain/usecases/like_message.dart';
import 'package:chat_application/domain/usecases/new_connection.dart';
import 'package:chat_application/domain/usecases/new_replay.dart';
import 'package:chat_application/domain/usecases/remove_new_notifications.dart';
import 'package:chat_application/domain/usecases/save_group_chat.dart';
import 'package:chat_application/domain/usecases/save_one_message.dart';
import 'package:chat_application/domain/usecases/save_personla_chat.dart';
import 'package:chat_application/domain/usecases/send_offline_events.dart';
import 'package:chat_application/domain/usecases/share_discussion.dart';
import 'package:chat_application/domain/usecases/update_group.dart';
import 'package:chat_application/domain/usecases/update_message.dart';
import 'package:chat_application/domain/usecases/uploade_file.dart';
import 'package:chat_application/domain/usecases/user_login.dart';
import 'package:chat_application/domain/usecases/user_logout.dart';
import 'package:chat_application/presentation/cubits/app_start/app_start_cubit.dart';
import 'package:chat_application/presentation/cubits/authentication/login/login_cubit.dart';
import 'package:chat_application/presentation/cubits/change_status/change_status_cubit.dart';
import 'package:chat_application/presentation/cubits/chat_tab/chat_tab_cubit.dart';
import 'package:chat_application/presentation/cubits/create_group/create_group_cubit.dart';
import 'package:chat_application/presentation/cubits/current_screen/current_screen_cubit.dart';
import 'package:chat_application/presentation/cubits/discussion_choose_file/discussion_choose_file_cubit.dart';
import 'package:chat_application/presentation/cubits/discussion_repalies/discussion_repalies_cubit.dart';
import 'package:chat_application/presentation/cubits/discusstion_write_text/discussion_write_text_cubit.dart';
import 'package:chat_application/presentation/cubits/edit_discussion/edit_discussion_cubit.dart';
import 'package:chat_application/presentation/cubits/emoji/emoji_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_archive_messages/fetch_archive_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_members/fetch_members_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/get_id_discussion/cubit/get_id_discussion_cubit.dart';
import 'package:chat_application/presentation/cubits/get_user_data/get_user_data_cubit.dart';
import 'package:chat_application/presentation/cubits/like_message/like_message_cubit.dart';
import 'package:chat_application/presentation/cubits/new_message/new_message_cubit.dart';
import 'package:chat_application/presentation/cubits/remove_new_notifications/remove_new_notifications_cubit.dart';
import 'package:chat_application/presentation/cubits/select_member/select_member_cubit.dart';
import 'package:chat_application/presentation/cubits/send_offline_events/send_offline_events_cubit.dart';
import 'package:chat_application/presentation/cubits/send_replay/send_replay_cubit.dart';
import 'package:chat_application/presentation/cubits/share_message/share_message_cubit.dart';
import 'package:chat_application/presentation/cubits/socket_listener/socket_listener_cubit.dart';
import 'package:chat_application/presentation/cubits/update_group/update_group_cubit.dart';
import 'package:chat_application/presentation/cubits/uploade_file/uploade_file_cubit.dart';
import 'package:chat_application/presentation/cubits/user_connection/user_connection_cubit.dart';
import 'package:chat_application/presentation/cubits/user_status/user_status_cubit.dart';
import 'package:chat_application/presentation/cubits/view_send_box/view_discussion_box_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logger/logger.dart';
import '../data/data_sources/local_data_sources/app_repository_local_data_source.dart';
import '../data/data_sources/local_data_sources/group_chat_local_data_source.dart';
import '../data/data_sources/local_data_sources/personal_chat_local_data_source.dart';
import '../data/data_sources/local_data_sources/reply_local_data_source.dart';
import '../data/data_sources/local_data_sources/sender_local_data_source.dart';
import '../data/data_sources/local_data_sources/user_info_local_data_source.dart';
import '../data/repositories/app_repository_impl.dart';
import '../domain/repositories/app_repository.dart';
import '../domain/usecases/change_font_size.dart';
import '../domain/usecases/get_preferred_font_size.dart';
import '../presentation/cubits/archive_discussion/archive_discussion_cubit.dart';
import '../presentation/cubits/cubit/get_current_life_cycle_state_cubit.dart';
import '../presentation/cubits/font/font_cubit.dart';
import '../presentation/cubits/languages/languages_cubit.dart';
import '../presentation/cubits/play_sound/play_sound_cubit.dart';
import '../presentation/cubits/share_discussion_group/share_discussion_group_cubit.dart';
import '../presentation/cubits/who_is_the_message/who_is_the_message_cubit.dart';

final getItInstance = GetIt.I;

/// Set by tests so the demo server stays quiet and timers don't leak.
bool isTestMode = false;

Future init() async {
  ///LIBRARY
  if (AppConfig.useMockApi) {
    final server = InAppMockServer(lively: AppConfig.mockLively && !isTestMode);
    getItInstance.registerSingleton<InAppMockServer>(server);
    getItInstance.registerLazySingleton<Client>(() => server.httpClient);
    getItInstance.registerLazySingleton(
        () => SocketClient(connector: server.connectSocket));
  } else {
    getItInstance.registerLazySingleton<Client>(() => Client());
    getItInstance.registerLazySingleton(() => SocketClient());
  }
  getItInstance.registerLazySingleton<AudioPlayer>(() => AudioPlayer());
  getItInstance
      .registerLazySingleton<ApiClient>(() => ApiClient(getItInstance()));

  getItInstance.registerLazySingleton(() => Logger(
          printer: PrettyPrinter(
        errorMethodCount: 0,
        methodCount: 0,
        lineLength: 0,
      )));

  getItInstance.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  ///LOCAL DATA SOURCES
  getItInstance.registerLazySingleton<AppRepositoryLocalDataSource>(
      () => AppRepositoryLocalDataSourceImpl());
  getItInstance.registerLazySingleton<AuthenticationLocalDataSource>(
      () => AuthenticationLocalDataSourceImpl());
  getItInstance.registerLazySingleton<ChatLocalDataSource>(
      () => ChatLocalDataSourceImpl());
  getItInstance.registerLazySingleton<GroupChatLocalDataSource>(
      () => GroupChatLocalDataSourceImpl());
  getItInstance.registerLazySingleton<UserInfoLocalDataSource>(
      () => UserInfoLocalDataSourceImpl());
  getItInstance.registerLazySingleton<PersonalChatLocalDataSource>(
      () => PersonalChatLocalDataSourceImpl());
  getItInstance.registerLazySingleton<SenderLocalDataSource>(
      () => SenderLocalDataSourceImpl());
  getItInstance.registerLazySingleton<ReplyLocalDataSource>(
      () => ReplyLocalDataSourceImpl());

  getItInstance.registerLazySingleton<MessagesLocalDataSource>(
      () => MessagesLocalDataSourceImpl());
  getItInstance.registerLazySingleton<OfflineEventsLocalDataSource>(
      () => OfflineEventsLocalDataSourceImpl());

  ///REMOTELY DATA SOURCES
  getItInstance.registerLazySingleton<AuthenticationRemoteDataSource>(
      () => AuthenticationRemoteDataSourceImpl(apiClient: getItInstance()));

  getItInstance.registerLazySingleton<ChatRemoteDataSource>(
      () => ChatRemoteDataSourceImpl(apiClient: getItInstance()));

  getItInstance.registerLazySingleton<SocketDataSource>(
      () => SocketDataSourceImpl(socketClient: getItInstance()));

  /// USE CASES
  getItInstance.registerLazySingleton<ChangeLanguage>(
      () => ChangeLanguage(getItInstance()));
  getItInstance.registerLazySingleton<FetchMembersFromLocal>(
      () => FetchMembersFromLocal(getItInstance()));

  getItInstance.registerLazySingleton<GetPreferredLanguage>(
      () => GetPreferredLanguage(getItInstance()));
  getItInstance.registerLazySingleton<ChangeFontSize>(
      () => ChangeFontSize(getItInstance()));

  getItInstance.registerLazySingleton<GetPreferredFontSize>(
      () => GetPreferredFontSize(getItInstance()));
  getItInstance
      .registerLazySingleton<UserLogin>(() => UserLogin(getItInstance()));

  getItInstance
      .registerLazySingleton<GetToken>(() => GetToken(getItInstance()));

  getItInstance
      .registerLazySingleton<UserLogout>(() => UserLogout(getItInstance()));
  getItInstance.registerLazySingleton<FetchUserChat>(
      () => FetchUserChat(getItInstance()));

  getItInstance.registerLazySingleton<FetchOldMessages>(
      () => FetchOldMessages(getItInstance()));

  getItInstance.registerLazySingleton<NewConnection>(
      () => NewConnection(getItInstance()));

  getItInstance.registerLazySingleton<CloseConnection>(
      () => CloseConnection(getItInstance()));

  getItInstance
      .registerLazySingleton<GetUserData>(() => GetUserData(getItInstance()));

  getItInstance.registerLazySingleton<AddNewMessage>(
      () => AddNewMessage(getItInstance()));

  getItInstance
      .registerLazySingleton<LikeMessage>(() => LikeMessage(getItInstance()));

  getItInstance.registerLazySingleton<ChangeMessageStatus>(
      () => ChangeMessageStatus(getItInstance()));

  getItInstance
      .registerLazySingleton<NewReplay>(() => NewReplay(getItInstance()));

  getItInstance.registerLazySingleton<RemoveNewNotifications>(
      () => RemoveNewNotifications(getItInstance()));

  getItInstance.registerLazySingleton<EditDiscussion>(
      () => EditDiscussion(getItInstance()));
  getItInstance.registerLazySingleton<UpdateMessage>(
      () => UpdateMessage(getItInstance()));

  getItInstance.registerLazySingleton<ShareDiscussion>(
      () => ShareDiscussion(getItInstance()));

  getItInstance
      .registerLazySingleton<UpdateGroup>(() => UpdateGroup(getItInstance()));
  getItInstance.registerLazySingleton<FetchArchivedMessages>(
      () => FetchArchivedMessages(getItInstance()));
  getItInstance
      .registerLazySingleton<CreateGroup>(() => CreateGroup(getItInstance()));
  getItInstance.registerLazySingleton<SaveOneMessage>(
      () => SaveOneMessage(getItInstance()));
  getItInstance
      .registerLazySingleton<UploadeFile>(() => UploadeFile(getItInstance()));

  getItInstance.registerLazySingleton<FetchOldEvents>(
      () => FetchOldEvents(getItInstance()));
  getItInstance.registerLazySingleton<SaveGroupChat>(
      () => SaveGroupChat(getItInstance()));

  getItInstance.registerLazySingleton<SavePersonalChat>(
      () => SavePersonalChat(getItInstance()));

  getItInstance.registerLazySingleton<SendOfflineEvents>(
      () => SendOfflineEvents(getItInstance()));

  ///Repository

  getItInstance.registerLazySingleton<AppRepository>(
    () => AppRepositoryImpl(
      appRepositoryLocalDataSource: getItInstance(),
    ),
  );

  getItInstance.registerLazySingleton<AuthenticationRepository>(() =>
      AuthenticationRepositoryImpl(
          authenticationRemoteDataSource: getItInstance(),
          authenticationLocalDataSource: getItInstance()));

  getItInstance.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      chatSocketDataSource: getItInstance(),
      authenticationLocalDataSource: getItInstance(),
      groupChatLocalDataSource: getItInstance(),
      personalLocalDataSource: getItInstance(),
      chatRemoteDataSource: getItInstance(),
      networkInfo: getItInstance(),
      messagesLocalDataSource: getItInstance(),
    ),
  );

  getItInstance.registerLazySingleton<SocketRepository>(
    () => SocketRepositoryImpl(
        networkInfo: getItInstance(),
        groupChatLocalDataSource: getItInstance(),
        offlineEventsLocalDataSource: getItInstance(),
        personalChatLocalDataSource: getItInstance(),
        chatSocketDataSource: getItInstance(),
        authenticationLocalDataSource: getItInstance()),
  );

  /// BLOC
  getItInstance.registerSingleton(DiscussionChooseFileCubit());
  getItInstance.registerSingleton(UploadFileCubit(getItInstance()));
  getItInstance.registerFactory(() => GetUserDataCubit(getItInstance()));
  getItInstance.registerSingleton(DiscussionWriteTextCubit());
  getItInstance.registerSingleton(EmojiCubit());
  getItInstance.registerFactory(() => ArchiveDiscussionCubit());
  getItInstance.registerSingleton(LanguageCubit(
      getPreferredLanguage: GetPreferredLanguage(getItInstance()),
      updateLanguage: ChangeLanguage(getItInstance())));
  getItInstance.registerSingleton(FontCubit(
      getPreferredFont: GetPreferredFontSize(getItInstance()),
      updateFont: ChangeFontSize(getItInstance())));
  getItInstance.registerSingleton(SendBoxCubit());
  getItInstance.registerSingleton(AppearanceCubit());
  getItInstance.registerSingleton(UserConnectionCubit(
      fetchOldEvents: getItInstance(),
      closeConnection: getItInstance(),
      newConnection: getItInstance()));
  getItInstance.registerSingleton(ChatTabCubit());
  getItInstance.registerSingleton(ShareDiscussionGroupCubit());
  getItInstance.registerSingleton(SelectMemberCubit());
  getItInstance.registerSingleton(AppStartCubit(
    getToken: getItInstance(),
    userLogout: getItInstance(),
    getUserData: getItInstance(),
    closeConnection: getItInstance(),
  ));
  getItInstance.registerFactory(
    () => LoginCubit(
      fetchOldEvents: getItInstance(),
      userLogin: getItInstance(),
      getUserData: getItInstance(),
      newConnection: getItInstance(),
    ),
  );
  getItInstance.registerSingleton(FetchArchiveMessagesCubit(getItInstance()));
  getItInstance.registerSingleton(GetCurrentLifeCycleStateCubit());
  getItInstance.registerSingleton(CurrentScreenCubit());

  getItInstance.registerSingleton(
    PlaySoundCubit(
        currentScreenCubit: getItInstance(),
        player: getItInstance(),
        lifeCycleStateCubit: getItInstance()),
  );

  getItInstance
      .registerSingleton(WhoIsTheMessageCubit(getUserData: getItInstance()));
  //getItInstance.registerFactory(() => WhoIsTheMessageCubit(getUserData: getItInstance()));
  getItInstance.registerSingleton(
    FetchChatCubit(
      getUserData: getItInstance(),
      fetchUserChat: getItInstance(),
      saveGroupChat: getItInstance(),
      savePersonalChat: getItInstance(),
    ),
  );
  getItInstance.registerSingleton(FetchMessagesCubit(
      fetchArchiveMessagesCubit: getItInstance(),
      fetchChatCubit: getItInstance(),
      fetchOldMessages: getItInstance(),
      saveOneMessage: getItInstance(),
      discussionEvents: getItInstance()));
  getItInstance.registerFactory(() => DiscussionRepliesCubit());
  getItInstance.registerFactory(
      () => FetchMembersCubit(fetchMembersFromLocal: getItInstance()));

  getItInstance
      .registerFactory(() => CreateGroupCubit(createGroup: getItInstance()));

  getItInstance.registerFactory(
      () => SendOfflineEventsCubit(sendOfflineEvents: getItInstance()));

  getItInstance.registerSingleton(
    UserStatusCubit(
      sendOfflineEventsCubit: getItInstance(),
      getUserData: getItInstance(),
      fetchOldEvents: getItInstance(),
    ),
  );

  getItInstance.registerSingleton(SocketListenerCubit(
    whoIsTheMessageCubit: getItInstance(),
    fetchChatCubit: getItInstance(),
    userStatusCubit: getItInstance(),
    fetchMessagesCubit: getItInstance(),
  ));

  getItInstance.registerSingleton(RemoveNewNotificationsCubit(
    removeNewNotifications: getItInstance(),
    fetchChatCubit: getItInstance(),
  ));
  getItInstance.registerFactory(() => NewMessageCubit(
        getUserData: getItInstance(),
        addNewMessage: getItInstance(),
        fetchMessagesCubit: getItInstance(),
      ));

  getItInstance.registerFactory(() => LikeMessageCubit(
        likeMessage: getItInstance(),
        fetchMessagesCubit: getItInstance(),
      ));
  getItInstance.registerSingleton(ChangeStatusCubit(
    changeMessageStatus: getItInstance(),
    fetchMessagesCubit: getItInstance(),
  ));
  getItInstance.registerSingleton(SendReplayCubit(newReplay: getItInstance()));

  getItInstance.registerSingleton(GetIdDiscussionCubit());
  getItInstance.registerFactory(() => EditDiscussionCubit(
        editDiscussion: getItInstance(),
        fetchMessagesCubit: getItInstance(),
      ));
  getItInstance.registerFactory(
      () => ShareMessageCubit(shareDiscussion: getItInstance()));
  getItInstance
      .registerFactory(() => UpdateGroupCubit(updateGroup: getItInstance()));
}
