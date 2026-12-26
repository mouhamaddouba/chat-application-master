import 'dart:async';
import 'package:chat_application/app_localizations.dart';
import 'package:chat_application/common/utilities/notification_service.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/main.dart';
import 'package:chat_application/presentation/cubits/archive_discussion/archive_discussion_cubit.dart';
import 'package:chat_application/presentation/cubits/chat_tab/chat_tab_cubit.dart';
import 'package:chat_application/presentation/cubits/cubit/get_current_life_cycle_state_cubit.dart';
import 'package:chat_application/presentation/cubits/current_screen/current_screen_cubit.dart';
import 'package:chat_application/presentation/cubits/emoji/emoji_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_archive_messages/fetch_archive_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/font/font_cubit.dart';
import 'package:chat_application/presentation/cubits/get_id_discussion/cubit/get_id_discussion_cubit.dart';
import 'package:chat_application/presentation/cubits/languages/languages_cubit.dart';
import 'package:chat_application/presentation/cubits/new_message/new_message_cubit.dart';
import 'package:chat_application/presentation/cubits/play_sound/play_sound_cubit.dart';
import 'package:chat_application/presentation/cubits/search/search_text_cubit.dart';
import 'package:chat_application/presentation/cubits/select_member/select_member_cubit.dart';
import 'package:chat_application/presentation/cubits/send_offline_events/send_offline_events_cubit.dart';
import 'package:chat_application/presentation/cubits/socket_listener/socket_listener_cubit.dart';
import 'package:chat_application/presentation/cubits/uploade_file/uploade_file_cubit.dart';
import 'package:chat_application/presentation/cubits/user_connection/user_connection_cubit.dart';
import 'package:chat_application/presentation/cubits/user_status/user_status_cubit.dart';
import 'package:chat_application/presentation/cubits/who_is_the_message/who_is_the_message_cubit.dart';
import 'package:chat_application/presentation/screens/splash/splash_screen.dart';
import 'package:chat_application/presentation/themes/app_colors.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'common/constants/languages.dart';
import 'common/utilities/show_toast_message.dart';
import 'data/core/socket_client.dart';

class ChatApp extends StatefulWidget {
  const ChatApp({super.key});

  @override
  State<ChatApp> createState() => _ChatAppState();
}

class _ChatAppState extends State<ChatApp> {
  late UserStatusCubit userStatusCubit;
  late SocketListenerCubit socketListenerCubit;
  late UserConnectionCubit userConnectionCubit;
  late PlaySoundCubit playSoundCubit;
  ConnectivityResult connectionStatus = ConnectivityResult.none;
  final Connectivity connectivity = Connectivity();
  late StreamSubscription<ConnectivityResult> connectivitySubscription;
  SocketClient client = SocketClient();

  @override
  void initState() {
    super.initState();
    userStatusCubit = getItInstance<UserStatusCubit>();
    socketListenerCubit = getItInstance<SocketListenerCubit>();
    userConnectionCubit = getItInstance<UserConnectionCubit>();
    playSoundCubit = getItInstance<PlaySoundCubit>();

    initConnectivity();
    connectivitySubscription =
        connectivity.onConnectivityChanged.listen((connectionStatus) {
      if (connectionStatus == ConnectivityResult.wifi ||
          connectionStatus == ConnectivityResult.mobile) {
        getItInstance<SocketClient>().startListening(onDataReceived: (data) {
          socketListenerCubit.receiveEventFromServer(data);
        });
        userConnectionCubit.connection();
        showToastMessage(message: "connect", color: Colors.greenAccent);
      } else if (connectionStatus == ConnectivityResult.none) {
        client.closeConnection();
        userConnectionCubit.disConnection();
        showToastMessage(message: "disConnect", color: Colors.redAccent);
      }
    });
  }

  @override
  void dispose() {
    connectivitySubscription.cancel();
    super.dispose();
  }

  Future<void> initConnectivity() async {
    late ConnectivityResult result;
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      result = await connectivity.checkConnectivity();
    } on PlatformException catch (e) {
      logger.e('Couldn\'t check connectivity status $e');
      return;
    }

    if (!mounted) {
      return Future.value(null);
    }

    return _updateConnectionStatus(result);
  }

  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    setState(() {
      connectionStatus = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(428, 926),
      builder: () => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => getItInstance<ChatTabCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<FetchChatCubit>(),
          ),
          BlocProvider(
            create: (context) => SearchTextCubit(),
          ),
          BlocProvider(
            create: (context) => getItInstance<LanguageCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<FontCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<ArchiveDiscussionCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<ChatTabCubit>(),
          ),
          BlocProvider(
            create: (context) => EmojiCubit(),
          ),
          BlocProvider(
            create: (context) => getItInstance<SelectMemberCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<FetchMessagesCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<UserStatusCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<UserConnectionCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<UserStatusCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<NewMessageCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<UploadFileCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<EmojiCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<GetIdDiscussionCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<SendOfflineEventsCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<FetchArchiveMessagesCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<WhoIsTheMessageCubit>(),
          ),
          BlocProvider(
            create: (context) => getItInstance<CurrentScreenCubit>(),
          ),
          BlocProvider(
            create: (context) => playSoundCubit,
          ),
          //   BlocProvider(
          //   create: (context) => getCurrentChatIdCubit,
          // ),
        ],
        child: BlocBuilder<LanguageCubit, Locale>(
          builder: (context, languageCode) {
            return LifeCycleManager(
              child: MaterialApp(
                builder: (context, widget) {
                  //add this line
                  ScreenUtil.setContext(context);
                  // final MediaQueryData data = MediaQuery.of(context);
                  return BlocBuilder<FontCubit, double>(
                    builder: (context, fontScale) {
                      return MediaQuery(
                        //Setting font does not change with system font size
                        data: MediaQuery.of(context)
                            .copyWith(textScaleFactor: fontScale),
                        child: widget ?? const SizedBox(),
                      );
                    },
                  );
                },
                title: 'Telework App',
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  fontFamily: GoogleFonts.roboto.toString(),
                  canvasColor: Colors.transparent,
                  primaryColor: AppColors.cornflowerBlue,
                  colorScheme: ColorScheme.fromSwatch()
                      .copyWith(secondary: AppColors.cornflowerBlue),
                ),
                supportedLocales:
                    Languages.languages.map((e) => Locale(e.code)).toList(),
                // add cubit here to change language
                locale: languageCode,
                //Locale(Languages.languages[0].code),
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                home: const Scaffold(
                  body: SplashScreen(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class LifeCycleManager extends StatefulWidget {
  const LifeCycleManager({super.key, required this.child});

  final Widget child;

  @override
  _LifeCycleManagerState createState() => _LifeCycleManagerState();
}

class _LifeCycleManagerState extends State<LifeCycleManager>
    with WidgetsBindingObserver {
  //late  AppLifecycleState appLifecycleState;
  late CurrentScreenCubit currentScreenCubit;
  late GetCurrentLifeCycleStateCubit getCurrentLifeCycleCubit;
  late PlaySoundCubit playSoundCubit;
  String chatId = '';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    currentScreenCubit = getItInstance<CurrentScreenCubit>();
    playSoundCubit = getItInstance<PlaySoundCubit>();
    getCurrentLifeCycleCubit = getItInstance<GetCurrentLifeCycleStateCubit>();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    super.didChangeAppLifecycleState(state);

    getCurrentLifeCycleCubit.getCurrentState(state);
    logger.w('AppLifecycleState: $state');
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getCurrentLifeCycleCubit,
      child: BlocBuilder<GetCurrentLifeCycleStateCubit, AppLifecycleState>(
        builder: (context, lifeCycleState) {
          return widget.child;
        },
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
