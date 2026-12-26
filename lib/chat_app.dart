import 'package:chat_application/app_localizations.dart';
import 'package:chat_application/common/constants/languages.dart';
import 'package:chat_application/common/utilities/app_keys.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/presentation/cubits/appearance/appearance_cubit.dart';
import 'package:chat_application/presentation/cubits/archive_discussion/archive_discussion_cubit.dart';
import 'package:chat_application/presentation/cubits/chat_tab/chat_tab_cubit.dart';
import 'package:chat_application/presentation/cubits/cubit/get_current_life_cycle_state_cubit.dart';
import 'package:chat_application/presentation/cubits/current_screen/current_screen_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_archive_messages/fetch_archive_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_messages/fetch_messages_cubit.dart';
import 'package:chat_application/presentation/cubits/font/font_cubit.dart';
import 'package:chat_application/presentation/cubits/languages/languages_cubit.dart';
import 'package:chat_application/presentation/cubits/play_sound/play_sound_cubit.dart';
import 'package:chat_application/presentation/cubits/search/search_text_cubit.dart';
import 'package:chat_application/presentation/cubits/user_status/user_status_cubit.dart';
import 'package:chat_application/presentation/cubits/who_is_the_message/who_is_the_message_cubit.dart';
import 'package:chat_application/presentation/screens/splash/splash_screen.dart';
import 'package:chat_application/presentation/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ChatApp extends StatelessWidget {
  const ChatApp({super.key, this.home});

  /// Tests can start on any screen.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getItInstance<ChatTabCubit>()),
        BlocProvider.value(value: getItInstance<FetchChatCubit>()),
        BlocProvider(create: (_) => SearchTextCubit()),
        BlocProvider.value(value: getItInstance<LanguageCubit>()),
        BlocProvider.value(value: getItInstance<FontCubit>()),
        BlocProvider.value(value: getItInstance<AppearanceCubit>()),
        BlocProvider(create: (_) => getItInstance<ArchiveDiscussionCubit>()),
        BlocProvider.value(value: getItInstance<FetchMessagesCubit>()),
        BlocProvider.value(value: getItInstance<UserStatusCubit>()),
        BlocProvider.value(value: getItInstance<FetchArchiveMessagesCubit>()),
        BlocProvider.value(value: getItInstance<WhoIsTheMessageCubit>()),
        BlocProvider.value(value: getItInstance<CurrentScreenCubit>()),
        BlocProvider.value(value: getItInstance<PlaySoundCubit>()),
      ],
      child: BlocBuilder<LanguageCubit, Locale>(
        builder: (context, locale) => BlocBuilder<AppearanceCubit, ThemeMode>(
          builder: (context, mode) => LifeCycleManager(
            child: MaterialApp(
              navigatorKey: appNavigatorKey,
              title: 'TeleworkPro',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              themeAnimationDuration: const Duration(milliseconds: 520),
              themeAnimationCurve: const Cubic(0.16, 1, 0.3, 1),
              locale: locale,
              supportedLocales:
                  Languages.languages.map((e) => Locale(e.code)).toList(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              builder: (context, child) => BlocBuilder<FontCubit, double>(
                builder: (context, fontScale) => MediaQuery(
                  // 1.1 / 1.2 / 1.4 are the saved small / medium / large sizes.
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear((fontScale / 1.1).clamp(0.9, 1.35)),
                  ),
                  child: child ?? const SizedBox(),
                ),
              ),
              home: home ?? const SplashScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tells the app whether it is in the foreground (sounds, notifications).
class LifeCycleManager extends StatefulWidget {
  const LifeCycleManager({super.key, required this.child});

  final Widget child;

  @override
  State<LifeCycleManager> createState() => _LifeCycleManagerState();
}

class _LifeCycleManagerState extends State<LifeCycleManager>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    getItInstance<GetCurrentLifeCycleStateCubit>().getCurrentState(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
