import 'package:bloc/bloc.dart';
import 'package:chat_application/common/utilities/convert_left_to_error_message.dart';
import 'package:chat_application/domain/entities/create_group_params.dart';
import 'package:chat_application/domain/entities/group_entitiy.dart';
import 'package:chat_application/domain/usecases/create_group.dart';
import 'package:material_ui/material_ui.dart';

part 'create_group_state.dart';

class CreateGroupCubit extends Cubit<CreateGroupState> {
  final CreateGroup createGroup;
  CreateGroupCubit({required this.createGroup}) : super(CreateGroupInitial());

  Future<void> createNewGroup({
    required BuildContext context,
    required String groupName,
    required String descriptionName,
    required List<String> membersIds,
    required String groupLogo,
  }) async {
    emit(CreateGroupLoading());
    final createGroupResponse = await createGroup.call(CreateGroupParams(
        name: groupName,
        description: descriptionName,
        members: membersIds,
        logo: groupLogo));
    createGroupResponse.fold((l) {
      final msg = convertLeftToErrorMessage(context, error: l);
      emit(CreateGroupError(message: msg));
    }, (groupEntity) {
      emit(CreateGroupSuccessfully(group: groupEntity));
    });
  }
}
