import 'package:bloc/bloc.dart';
import 'package:chat_application/domain/entities/personal_entity.dart';

class SelectMemberCubit extends Cubit<List<PersonalEntity>> {
  List<PersonalEntity> members = [];
  SelectMemberCubit() : super([]);

  void selectMember(PersonalEntity personal) {
    if (members.contains(personal)) {
      members.remove(personal);
    } else {
      members.add(personal);
    }
    emit([]);
    emit(members);
  }
}
