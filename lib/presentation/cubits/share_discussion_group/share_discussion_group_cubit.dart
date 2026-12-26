import 'package:flutter_bloc/flutter_bloc.dart';

class ShareDiscussionGroupCubit extends Cubit<List<String>> {
  List<String> members = [];
  ShareDiscussionGroupCubit() : super([]);
  // selectMember(String id) {
  //   if (members.contains(id)) {
  //     members.remove(id);
  //   } else {
  //     members.add(id);
  //   }
  //   emit([]);
  //   emit(members);
  // }
}
