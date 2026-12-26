import 'package:bloc/bloc.dart';

class GetIdDiscussionCubit extends Cubit<String> {
  GetIdDiscussionCubit() : super('');

  void onGetIdDiscussion(String id) {
    emit(id);
  }

  void onClearNewEditForDiscussion() {
    emit('');
  }
}
