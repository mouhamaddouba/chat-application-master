import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/app_start/app_start_cubit.dart';
import 'package:chat_application/presentation/cubits/appearance/appearance_cubit.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../motion/entrance.dart';
import '../../motion/sheet.dart';
import '../../motion/soft_route.dart';
import '../../session.dart';
import '../../theme/tokens.dart';
import '../../widgets/avatar.dart';
import '../../widgets/kit.dart';
import '../../widgets/states.dart';
import '../login/login_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';

Future<void> showAccountSheet(BuildContext context, UserEntity user) =>
    showSoftSheet(context, builder: (_) => _AccountSheet(user: user, host: context));

/// Signs out after a calm confirmation.
Future<void> confirmSignOut(BuildContext context) async {
  final ok = await showSoftConfirm(
    context,
    title: 'sign_out_title'.t(context),
    message: 'sign_out_message'.t(context),
    confirm: 'sign_out'.t(context),
    cancel: 'cancel'.t(context),
    danger: true,
    icon: Icons.logout_rounded,
  );
  if (!ok || !context.mounted) return;
  Session.stop();
  await getItInstance<AppStartCubit>().logout(context);
  getItInstance<FetchChatCubit>()
    ..groups = []
    ..personals = [];
  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
    FadeRoute(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}

class _AccountSheet extends StatelessWidget {
  const _AccountSheet({required this.user, required this.host});
  final UserEntity user;
  final BuildContext host;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    void go(Widget page) {
      Navigator.pop(context);
      Navigator.of(host).push(SoftRoute(builder: (_) => page));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeSlideIn(
            child: Row(
              children: [
                Avatar(seed: user.id ?? '', name: user.name, url: user.image, size: 58, ring: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name ?? '', style: context.text.titleLarge),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(color: t.online, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text('online_now'.t(context), style: context.text.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Divider(color: t.line, height: 1),
          const SizedBox(height: 6),
          FadeSlideIn(
            delay: const Duration(milliseconds: 40),
            child: SoftRow(
              icon: Icons.person_rounded,
              title: 'profile'.t(context),
              onTap: () => go(ProfileScreen(user: user)),
            ),
          ),
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: SoftRow(
              icon: Icons.tune_rounded,
              title: 'settings'.t(context),
              color: t.accent2,
              onTap: () => go(const SettingsScreen()),
            ),
          ),
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            child: BlocBuilder<AppearanceCubit, ThemeMode>(
              builder: (context, mode) {
                final dark = mode == ThemeMode.dark;
                return SoftRow(
                  icon: dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  title: 'dark_mode'.t(context),
                  color: t.closed,
                  trailing: Switch(
                    value: dark,
                    activeTrackColor: t.accent,
                    activeThumbColor: t.onAccent,
                    inactiveTrackColor: t.sunken,
                    inactiveThumbColor: t.surface,
                    trackOutlineColor: WidgetStatePropertyAll(t.line),
                    onChanged: (v) => context
                        .read<AppearanceCubit>()
                        .set(v ? ThemeMode.dark : ThemeMode.light),
                  ),
                );
              },
            ),
          ),
          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            child: SoftRow(
              icon: Icons.logout_rounded,
              title: 'sign_out'.t(context),
              color: t.danger,
              onTap: () {
                Navigator.pop(context);
                confirmSignOut(host);
              },
            ),
          ),
        ],
      ),
    );
  }
}
