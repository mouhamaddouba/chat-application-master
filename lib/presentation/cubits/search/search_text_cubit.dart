import 'package:bloc/bloc.dart';

class SearchTextCubit extends Cubit<String> {
  SearchTextCubit() : super('');

  void onSearchTextChanged(String text) {
    emit(text);
  }

  void onClearSearchBox() {
    emit('');
  }
}
