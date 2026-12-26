import 'package:bloc/bloc.dart';


class CurrentScreenCubit extends Cubit<String> {
  String number = '0';
 
  CurrentScreenCubit() : super('0');

  void enterConversationScreen({required String chatId}) {
    number = chatId;
    
    emit(number);
  }

  void closeConversationScreen() {
    number = '0';
    emit(number);
  }
}
