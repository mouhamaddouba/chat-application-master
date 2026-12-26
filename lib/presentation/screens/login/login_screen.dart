// ignore_for_file: unnecessary_null_comparison

import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/common/utilities/show_snack_bar_message.dart';
import 'package:chat_application/presentation/cubits/authentication/login/login_cubit.dart';
import 'package:chat_application/presentation/layouts/rounded_button.dart';
import 'package:chat_application/presentation/layouts/rounded_text_field.dart';
import 'package:chat_application/presentation/screens/home/home_screen.dart';
import 'package:chat_application/presentation/themes/text_themes.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../di/git_it.dart';
import '../../cubits/font/font_cubit.dart';
import '../../cubits/languages/languages_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String email = '';
  String password = '';
  final langCubit = getItInstance<LanguageCubit>();
  final fontCubit = getItInstance<FontCubit>();
  late LoginCubit loginCubit;
  bool autoValidate = false;
  bool enableLogin = false;
  final GlobalKey<FormState> _keyForm = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();

  // login(LoginCubit loginCubit, LoginState loginState, String userEmail,
  //     String userPassword) async {
  //   await loginCubit.login(context: context, email: email, password: password);
  //   if (loginState is LoginSuccessfully) {
  //     print('.......');
  //     // Navigator.pushReplacement(
  //     //     context, MaterialPageRoute(builder: (context) => const HomeScreen()));
  //   } else if (loginState is LoginError) {
  //     showSnackBarMessage(context, loginState.errorMessage);
  //   }
  // }

  @override
  void initState() {
    fontCubit.loadPreferredFontSize();
    langCubit.loadPreferredLanguage();
    loginCubit = getItInstance<LoginCubit>();
    _emailController.addListener(() {
      setState(() {
        enableLogin = _passwordController.text.isNotEmpty &&
            _emailController.text.isNotEmpty;
      });
    });
    _passwordController.addListener(() {
      setState(() {
        enableLogin = _passwordController.text.isNotEmpty &&
            _emailController.text.isNotEmpty;
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getItInstance<LoginCubit>(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Form(
              key: _keyForm,
              autovalidateMode: autoValidate
                  ? AutovalidateMode.always
                  : AutovalidateMode.disabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 106.h, bottom: 16.h),
                    child: Image.asset('assets/images/login_image.png',
                        width: 240.w, height: 150.h, fit: BoxFit.cover),
                  ),
                  Text(TranslationConstants.welcome.t(context),
                      style: TextThemes.kBlackTitle
                          .copyWith(fontWeight: FontWeight.w400)),
                  SizedBox(height: 65.h),
                  RoundedTextField(
                      hint: TranslationConstants.domain.t(context),
                      isPassword: false,
                      prefixIcon: 'assets/svgs/domainIcon.svg'),
                  RoundedTextField(
                      controller: _emailController,
                      onChange: (String value) {
                        setState(() {
                          email = value.trim();
                        });
                      },
                      validate: (value) {
                        if (value == null) {
                          return 'Email is required';
                        } else if (!EmailValidator.validate(value.trim())) {
                          return 'Email should be in form: example@email.com';
                        }
                        return null;
                      },
                      hint: TranslationConstants.email.t(context),
                      isPassword: false,
                      prefixIcon: 'assets/svgs/user_name.svg'),
                  RoundedTextField(
                    controller: _passwordController,
                    onChange: (value) {
                      setState(() {
                        password = value;
                      });
                    },
                    validate: (value) {
                      if (value == null) {
                        return 'Password is required.';
                      } else if (value.length < 8) {
                        return 'Password should be larger or equal 8 characters';
                      }
                      return null;
                    },
                    hint: TranslationConstants.password.t(context),
                    isPassword: true,
                    prefixIcon: 'assets/svgs/password.svg',
                  ),
                  SizedBox(height: 76.h),
                  BlocListener<LoginCubit, LoginState>(
                    bloc: loginCubit,
                    listener: (context, state) {
                      if (state is LoginSuccessfully) {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    HomeScreen(user: state.user)));
                      } else if (state is LoginError) {
                        showSnackBarMessage(context, state.errorMessage);
                      }
                    },
                    child: BlocBuilder<LoginCubit, LoginState>(
                      bloc: loginCubit,
                      builder: (context, loginState) {
                        return RoundedButton(
                            title: TranslationConstants.signIn.t(context),
                            loading: loginState is LoginLoading ? true : false,
                            enable: enableLogin,
                            onTab: enableLogin
                                ? () async {
                                    if (_keyForm.currentState!.validate()) {
                                      await loginCubit.login(
                                          context: context,
                                          email: email,
                                          password: password);
                                    } else {
                                      setState(() {
                                        autoValidate = true;
                                      });
                                    }
                                  }
                                : null);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
