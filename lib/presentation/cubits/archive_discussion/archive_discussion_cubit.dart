import 'package:bloc/bloc.dart';

class ArchiveDiscussionCubit extends Cubit<List<String>> {
  List<String> archiveDiscussions = [];
  ArchiveDiscussionCubit() : super([]);

  void archive({required String id}) {
    archiveDiscussions.add(id);
    emit([]);
    emit(archiveDiscussions);
  }

  void undo({required String id}) {
    archiveDiscussions.remove(id);
    emit([]);
    emit(archiveDiscussions);
  }

  void clearArchiveDiscussion() {
    archiveDiscussions.clear();
    emit([]);
  }
}
