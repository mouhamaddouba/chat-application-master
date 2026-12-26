import 'package:bloc/bloc.dart';

import '../../../main.dart';

class SendBoxCubit extends Cubit<bool> {
  SendBoxCubit() : super(false);

  viewSendBox() {
    emit(true);
  }

  hideSendBox() {
    emit(false);
  }
}
