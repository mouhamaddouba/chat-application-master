import 'package:bloc/bloc.dart';

class DiscussionRepliesCubit extends Cubit<List<String>> {
  List<String> repliesViewed = [];
  DiscussionRepliesCubit() : super([]);

  void showReplies(String messageId) {
    repliesViewed.add(messageId);
    emit([]);
    emit(repliesViewed);
  }

  void hideReplies(String messageID) {
    for (int i = 0; i < repliesViewed.length; i++) {
      if (repliesViewed[i] == messageID) {
        repliesViewed.removeAt(i);
      }
    }
    emit([]);
    emit(repliesViewed);
  }
}
