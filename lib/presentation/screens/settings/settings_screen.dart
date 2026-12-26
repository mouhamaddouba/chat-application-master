import 'package:chat_application/presentation/cubits/appearance/appearance_cubit.dart';
import 'package:chat_application/presentation/cubits/font/font_cubit.dart';
import 'package:chat_application/presentation/cubits/languages/languages_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/constants/languages.dart';
import '../../../common/extentions/string_extension.dart';
import '../../../data/core/app_config.dart';
import '../../motion/entrance.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme/tokens.dart';
import '../../widgets/kit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            Row(
              children: [
                IconBtn(
                  icon: context.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                  onTap: () => Navigator.maybePop(context),
                ),
                const SizedBox(width: 12),
                Text('settings'.t(context), style: context.text.headlineSmall),
              ],
            ),
            SectionLabel('app_languages'.t(context)),
            FadeSlideIn(
              child: Column(
                children: [
                  for (final l in Languages.languages)
                    _ChoiceRow(
                      selected: lang == l.code,
                      title: l.value,
                      leading: Text(
                        const {'ar': 'ع', 'en': 'En', 'ja': '日'}[l.code] ?? l.code,
                        style: context.text.titleMedium?.copyWith(color: t.accent),
                      ),
                      onTap: () => context.read<LanguageCubit>().toggleLanguage(l),
                    ),
                ],
              ),
            ),
            SectionLabel('font_size'.t(context)),
            FadeSlideIn(
              delay: const Duration(milliseconds: 60),
              child: BlocBuilder<FontCubit, double>(
                builder: (context, size) => Column(
                  children: [
                    _FontSizes(current: size),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: Panel(
                        child: Text('font_preview'.t(context), style: context.text.bodyLarge),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SectionLabel('appearance'.t(context)),
            FadeSlideIn(
              delay: const Duration(milliseconds: 120),
              child: BlocBuilder<AppearanceCubit, ThemeMode>(
                builder: (context, mode) => Row(
                  children: [
                    for (final (m, icon, key) in [
                      (ThemeMode.light, Icons.light_mode_rounded, 'light'),
                      (ThemeMode.dark, Icons.dark_mode_rounded, 'dark'),
                      (ThemeMode.system, Icons.brightness_auto_rounded, 'system'),
                    ]) ...[
                      Expanded(
                        child: _Tile(
                          selected: mode == m,
                          icon: icon,
                          label: key.t(context),
                          onTap: () => context.read<AppearanceCubit>().set(m),
                        ),
                      ),
                      if (m != ThemeMode.system) const SizedBox(width: 10),
                    ],
                  ],
                ),
              ),
            ),
            SectionLabel('about'.t(context)),
            FadeSlideIn(
              delay: const Duration(milliseconds: 180),
              child: Panel(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  children: [
                    SoftRow(
                      icon: Icons.info_rounded,
                      title: 'TeleworkPro',
                      subtitle: 'version_line'.t(context),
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
          ],
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({required this.selected, required this.title, required this.leading, required this.onTap});
  final bool selected;
  final String title;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.settle,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(Gap.radiusM),
          border: Border.all(color: selected ? t.accent : Colors.transparent, width: 1.5),
        ),
        child: Row(
          children: [
            SizedBox(width: 34, child: Center(child: leading)),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: context.text.titleSmall)),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: Motion.base,
              curve: Curves.easeOutBack,
              child: Icon(Icons.check_circle_rounded, color: t.accent),
            ),
          ],
        ),
      ),
    );
  }
}

class _FontSizes extends StatelessWidget {
  const _FontSizes({required this.current});
  final double current;

  @override
  Widget build(BuildContext context) {
    const sizes = [(1.1, 'text_small', 15.0), (1.2, 'text_medium', 18.0), (1.4, 'text_large', 22.0)];
    return Row(
      children: [
        for (var i = 0; i < sizes.length; i++) ...[
          Expanded(
            child: _Tile(
              selected: current == sizes[i].$1,
              label: sizes[i].$2.t(context),
              glyph: 'أ',
              glyphSize: sizes[i].$3,
              onTap: () => context.read<FontCubit>().onChangeFontSize(sizes[i].$1),
            ),
          ),
          if (i < sizes.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.selected,
    required this.label,
    required this.onTap,
    this.icon,
    this.glyph,
    this.glyphSize = 18,
  });
  final bool selected;
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final String? glyph;
  final double glyphSize;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = selected ? t.accent : t.inkSoft;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.settle,
        height: 92,
        decoration: BoxDecoration(
          color: selected ? t.accentSoft : t.surface,
          borderRadius: BorderRadius.circular(Gap.radiusM),
          border: Border.all(color: selected ? t.accent : Colors.transparent, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 30,
              child: Center(
                child: icon != null
                    ? Icon(icon, color: c)
                    : MediaQuery.withNoTextScaling(
                        child: Text(glyph ?? '',
                            style: TextStyle(fontSize: glyphSize, color: c, fontWeight: FontWeight.w600)),
                      ),
              ),
            ),
            const SizedBox(height: 6),
            Text(label, style: context.text.labelMedium?.copyWith(color: c)),
          ],
        ),
      ),
    );
  }
}
