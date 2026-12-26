import 'package:bloc/bloc.dart';

class ChatTabCubit extends Cubit<int> {
  ChatTabCubit() : super(0);

  void changeTab({required int number}) {
    emit(number);
  }
}
