import 'package:bloc/bloc.dart';


class SendBoxCubit extends Cubit<bool> {
  SendBoxCubit() : super(false);

  void viewSendBox() {
    emit(true);
  }

  void hideSendBox() {
    emit(false);
  }
}
