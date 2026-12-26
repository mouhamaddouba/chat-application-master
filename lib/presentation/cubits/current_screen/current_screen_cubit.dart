import 'package:bloc/bloc.dart';

import '../cubit/get_current_life_cycle_state_cubit.dart';

class CurrentScreenCubit extends Cubit<String> {
  String number = '0';
 
  CurrentScreenCubit() : super('0');

  enterConversationScreen({required String chatId}) {
    number = chatId;
    
    emit(number);
  }

  closeConversationScreen() {
    number = '0';
    emit(number);
  }
}
