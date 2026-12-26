import 'package:chat_application/data/core/app_config.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/domain/entities/language_entity.dart';
import 'package:chat_application/presentation/cubits/authentication/login/login_cubit.dart';
import 'package:chat_application/presentation/cubits/languages/languages_cubit.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/constants/languages.dart';
import '../../../common/extentions/string_extension.dart';
import '../../../common/utilities/show_toast_message.dart';
import '../../motion/entrance.dart';
import '../../motion/pressable.dart';
import '../../motion/soft_route.dart';
import '../../theme/tokens.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/kit.dart';
import '../home/home_screen.dart';
import '../splash/splash_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _loginCubit = getItInstance<LoginCubit>();
  final _workspace = TextEditingController(text: 'smagroup');
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final AnimationController _glow =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat(reverse: true);
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _email.addListener(() => setState(() => _emailError = null));
    _password.addListener(() => setState(() => _passwordError = null));
  }

  @override
  void dispose() {
    _glow.dispose();
    _workspace.dispose();
    _email.dispose();
    _password.dispose();
    _loginCubit.close();
    super.dispose();
  }

  bool get _ready => _email.text.trim().isNotEmpty && _password.text.isNotEmpty;

  void _submit() {
    FocusScope.of(context).unfocus();
    final email = _email.text.trim();
    final pass = _password.text;
    setState(() {
      _emailError = EmailValidator.validate(email) ? null : 'email_invalid'.t(context);
      _passwordError = pass.length >= 8 ? null : 'password_short'.t(context);
    });
    if (_emailError != null || _passwordError != null) return;
    _loginCubit.login(context: context, email: email, password: pass);
  }

  void _fillDemo() {
    _email.text = AppConfig.demoEmail;
    _password.text = AppConfig.demoPassword;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return BlocListener<LoginCubit, LoginState>(
      bloc: _loginCubit,
      listener: (context, state) {
        if (state is LoginSuccessfully) {
          Navigator.of(context).pushAndRemoveUntil(
            FadeRoute(builder: (_) => HomeScreen(user: state.user)),
            (_) => false,
          );
        } else if (state is LoginError) {
          showToastMessage(message: state.errorMessage, color: t.danger);
        }
      },
      child: Scaffold(
        backgroundColor: t.canvas,
        body: Stack(
          children: [
            AmbientGlow(animation: _glow),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const FadeSlideIn(child: _LanguagePicker()),
                        const SizedBox(height: 30),
                        const FadeSlideIn(
                          delay: Duration(milliseconds: 60),
                          scaleFrom: 0.9,
                          child: Center(child: BrandMark(size: 76)),
                        ),
                        const SizedBox(height: 22),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 120),
                          child: Text('welcome_back'.t(context),
                              textAlign: TextAlign.center, style: context.text.displaySmall),
                        ),
                        const SizedBox(height: 8),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 170),
                          child: Text('login_subtitle'.t(context),
                              textAlign: TextAlign.center, style: context.text.bodyMedium),
                        ),
                        const SizedBox(height: 30),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 230),
                          child: Panel(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                SoftField(
                                  controller: _workspace,
                                  hint: 'domain'.t(context),
                                  icon: Icons.apartment_rounded,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 12),
                                SoftField(
                                  controller: _email,
                                  hint: 'email'.t(context),
                                  icon: Icons.alternate_email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  errorText: _emailError,
                                ),
                                const SizedBox(height: 12),
                                SoftField(
                                  controller: _password,
                                  hint: 'password'.t(context),
                                  icon: Icons.lock_rounded,
                                  obscure: true,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _ready ? _submit() : null,
                                  errorText: _passwordError,
                                ),
                                const SizedBox(height: 20),
                                BlocBuilder<LoginCubit, LoginState>(
                                  bloc: _loginCubit,
                                  builder: (context, state) => SoftButton(
                                    label: 'sign_in'.t(context),
                                    loading: state is LoginLoading,
                                    onTap: _ready ? _submit : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (AppConfig.useMockApi) ...[
                          const SizedBox(height: 18),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 320),
                            child: _DemoHint(onFill: _fillDemo),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoHint extends StatelessWidget {
  const _DemoHint({required this.onFill});
  final VoidCallback onFill;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Pressable(
      onTap: onFill,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: t.accentSoft,
          borderRadius: BorderRadius.circular(Gap.radiusM),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: t.accent, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('demo_title'.t(context),
                      style: context.text.titleSmall?.copyWith(color: t.accent)),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text('${AppConfig.demoEmail} · ${AppConfig.demoPassword}',
                        style: context.text.bodySmall?.copyWith(color: t.inkSoft)),
                  ),
                ],
              ),
            ),
            Text('demo_fill'.t(context),
                style: context.text.labelLarge?.copyWith(color: t.accent)),
          ],
        ),
      ),
    );
  }
}

/// ع · EN · 日 — switch the language before signing in.
class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  static const _short = {'ar': 'ع', 'en': 'EN', 'ja': 'JA'};

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cubit = context.read<LanguageCubit>();
    final current = Localizations.localeOf(context).languageCode;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(99), boxShadow: t.softShadow),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final LanguageEntity l in Languages.languages)
              Pressable(
                onTap: () => cubit.toggleLanguage(l),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 380),
                  curve: const Cubic(0.16, 1, 0.3, 1),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: current == l.code ? t.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(_short[l.code] ?? l.code,
                      style: context.text.labelMedium?.copyWith(
                          color: current == l.code ? t.onAccent : t.inkSoft,
                          fontWeight: FontWeight.w600)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
