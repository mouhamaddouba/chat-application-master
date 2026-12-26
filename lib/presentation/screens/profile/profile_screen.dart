import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/user_entity.dart';
import 'package:chat_application/presentation/cubits/fetch_chat/fetch_chat_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../../data/core/app_config.dart';
import '../../motion/entrance.dart';
import '../../motion/soft_route.dart';
import '../../theme/tokens.dart';
import '../../widgets/avatar.dart';
import '../../widgets/kit.dart';
import '../home/account_sheet.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});
  final UserEntity user;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final chats = getItInstance<FetchChatCubit>();
    final unread = [
      ...chats.groups.map((g) => g.newNotifications ?? 0),
      ...chats.personals.map((p) => p.newNotifications ?? 0),
    ].fold<int>(0, (a, b) => a + b);
    return Scaffold(
      backgroundColor: t.canvas,
      body: Stack(
        children: [
          Container(
            height: 260,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [t.accent.withValues(alpha: 0.22), t.accent2.withValues(alpha: 0.10), t.canvas],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
              children: [
                Row(
                  children: [
                    IconBtn(
                      icon: context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                      onTap: () => Navigator.maybePop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: Hero(
                    tag: 'me-avatar',
                    child: Avatar(seed: user.id ?? '', name: user.name, url: user.image, size: 112, ring: true),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  child: Text(user.name ?? '', textAlign: TextAlign.center, style: context.text.headlineSmall),
                ),
                const SizedBox(height: 6),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 60),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: t.online, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Text('online_now'.t(context), style: context.text.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 110),
                  child: Row(
                    children: [
                      _Stat(value: '${chats.groups.length}', label: 'groups'.t(context)),
                      const SizedBox(width: 10),
                      _Stat(value: '${chats.personals.length}', label: 'individuals'.t(context)),
                      const SizedBox(width: 10),
                      _Stat(value: '$unread', label: 'unread'.t(context)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 160),
                  child: Panel(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        SoftRow(
                          icon: Icons.badge_rounded,
                          title: 'user_id'.t(context),
                          subtitle: user.id ?? '',
                          trailing: const SizedBox(),
                        ),
                        SoftRow(
                          icon: Icons.dns_rounded,
                          title: 'server'.t(context),
                          subtitle: (AppConfig.useMockApi ? 'server_demo' : 'server_live').t(context),
                          color: t.open,
                          trailing: const SizedBox(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 210),
                  child: Panel(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        SoftRow(
                          icon: Icons.tune_rounded,
                          title: 'settings'.t(context),
                          color: t.accent2,
                          onTap: () => Navigator.of(context).push(SoftRoute(builder: (_) => const SettingsScreen())),
                        ),
                        SoftRow(
                          icon: Icons.logout_rounded,
                          title: 'sign_out'.t(context),
                          color: t.danger,
                          onTap: () => confirmSignOut(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(Gap.radiusM),
          boxShadow: t.softShadow,
        ),
        child: Column(
          children: [
            Text(value, style: context.text.headlineSmall?.copyWith(color: t.accent)),
            Text(label, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}
