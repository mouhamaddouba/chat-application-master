import 'package:bloc/bloc.dart';

class GetIdDiscussionCubit extends Cubit<String> {
  GetIdDiscussionCubit() : super('');

  onGetIdDiscussion(String id) {
    emit(id);
  }

  onClearNewEditForDiscussion() {
    emit('');
  }
}
