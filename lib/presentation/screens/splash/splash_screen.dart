import 'dart:async';

import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/presentation/cubits/app_start/app_start_cubit.dart';
import 'package:chat_application/presentation/cubits/appearance/appearance_cubit.dart';
import 'package:chat_application/presentation/cubits/font/font_cubit.dart';
import 'package:chat_application/presentation/cubits/languages/languages_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/extentions/string_extension.dart';
import '../../motion/motion.dart';
import '../../motion/soft_route.dart';
import '../../theme/tokens.dart';
import '../../widgets/brand_mark.dart';
import '../home/home_screen.dart';
import '../login/login_screen.dart';

/// Draws the woven mark, reveals the name, then glides into the app.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1700))..forward();
  final _appStart = getItInstance<AppStartCubit>();
  bool _minTimePassed = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    getItInstance<LanguageCubit>().loadPreferredLanguage();
    getItInstance<FontCubit>().loadPreferredFontSize();
    getItInstance<AppearanceCubit>().load();
    WidgetsBinding.instance.addPostFrameCallback((_) => _appStart.start(context));
    Timer(const Duration(milliseconds: 1500), () {
      _minTimePassed = true;
      _maybeLeave(_appStart.state);
    });
  }

  void _maybeLeave(AppStartState state) {
    if (!_minTimePassed || _left || !mounted) return;
    Widget? next;
    if (state is AppStartAuthenticated) next = HomeScreen(user: state.user);
    if (state is AppStartUnAuthenticated || state is AppStartError) {
      next = const LoginScreen();
    }
    if (next == null) return;
    _left = true;
    final page = next;
    Navigator.of(context).pushReplacement(FadeRoute(builder: (_) => page));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return BlocListener<AppStartCubit, AppStartState>(
      bloc: _appStart,
      listener: (_, state) => _maybeLeave(state),
      child: Scaffold(
        backgroundColor: t.canvas,
        body: Stack(
          children: [
            const _Glow(),
            Center(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final draw = Motion.inOut.transform((_c.value / 0.62).clamp(0.0, 1.0));
                  final word = Motion.settle.transform(((_c.value - 0.45) / 0.55).clamp(0.0, 1.0));
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.scale(
                        scale: 0.9 + 0.1 * draw,
                        child: BrandMark(size: 96, progress: draw),
                      ),
                      const SizedBox(height: 22),
                      Opacity(
                        opacity: word,
                        child: Transform.translate(
                          offset: Offset(0, 14 * (1 - word)),
                          child: Column(
                            children: [
                              Text('TeleworkPro',
                                  style: context.text.headlineMedium?.copyWith(letterSpacing: -0.6)),
                              const SizedBox(height: 6),
                              Text('tagline'.t(context), style: context.text.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two soft colour clouds that drift slowly behind the content.
class _Glow extends StatefulWidget {
  const _Glow();

  @override
  State<_Glow> createState() => _GlowState();
}

class _GlowState extends State<_Glow> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AmbientGlow(animation: _c);
}

/// Shared by splash and login.
class AmbientGlow extends StatelessWidget {
  const AmbientGlow({super.key, required this.animation});
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final v = Curves.easeInOutSine.transform(animation.value);
          return Stack(
            children: [
              Positioned(
                top: -140 + 40 * v,
                left: -120 + 60 * v,
                child: _blob(t.accent.withValues(alpha: 0.20), 380),
              ),
              Positioned(
                bottom: -160 + 50 * v,
                right: -140 + 40 * (1 - v),
                child: _blob(t.accent2.withValues(alpha: 0.18), 420),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _blob(Color c, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [c, c.withValues(alpha: 0)]),
        ),
      );
}
