import 'package:bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:chat_application/domain/usecases/fetch_members.dart';
import '../../../common/utilities/convert_left_to_error_message.dart';
import '../../../domain/entities/no_params.dart';
import '../../../domain/entities/personal_entity.dart';

part 'fetch_members_state.dart';

class FetchMembersCubit extends Cubit<FetchMembersState> {
  FetchMembersFromLocal fetchMembersFromLocal;
  FetchMembersCubit({
    required this.fetchMembersFromLocal,
  }) : super(FetchMembersInitial());

  Future<void> fetchMembersFromLocalSource({required BuildContext context}) async {
    emit(FetchMembersLoading());
    final membersFromLocal = await fetchMembersFromLocal.call(NoParams());
    membersFromLocal.fold((l) {
      final msg = convertLeftToErrorMessage(context, error: l);
      emit(FetchMembersError(message: msg));
    }, (membersList) {
      emit(FetchMembersSuccessfully(members: membersList));
    });
  }
}
