import 'package:bloc/bloc.dart';

class DiscussionWriteTextCubit extends Cubit<String> {
  DiscussionWriteTextCubit() : super("");

  void changeText(String text) {
    emit(text);
  }
}
