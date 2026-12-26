import 'package:chat_application/common/constants/translation_constants.dart';
import 'package:chat_application/common/extentions/string_extension.dart';
import 'package:chat_application/domain/entities/app_error.dart';
import 'package:flutter/widgets.dart';

String convertLeftToErrorMessage(BuildContext context,
    {required AppError error}) {
  String message = '';
  if (error.errorType == ErrorType.network) {
    message = TranslationConstants.networkErrorMessage.t(context);
  } else if (error.errorType == ErrorType.api) {
    message = TranslationConstants.apiErrorMessage.t(context);
  } else if (error.errorType == ErrorType.database) {
    message = TranslationConstants.databaseErrorMessage.t(context);
  } else if (error.errorType == ErrorType.loginError) {
    message = TranslationConstants.loginErrorMessage.t(context);
  } else if (error.errorType == ErrorType.unauthorised) {
    message = TranslationConstants.unauthorisedErrorMessage.t(context);
  }
  return message;
}
