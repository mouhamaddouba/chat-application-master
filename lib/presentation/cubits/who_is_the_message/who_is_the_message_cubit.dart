import 'package:bloc/bloc.dart';
import '../../../domain/entities/no_params.dart';
import '../../../domain/usecases/get_user_data.dart';

class WhoIsTheMessageCubit extends Cubit<String> {
  GetUserData getUserData;
  WhoIsTheMessageCubit({
    required this.getUserData,
  }) : super('');

  Future<void> whoIsTheMessageFor({required String senderId, required String chatId}) async {
    final user = await getUserData.call(NoParams());
    user.fold((l) {}, (userData) {
      if (senderId != userData!.id) {
        emit('');
        emit(chatId);
      } else {
        emit('');
      }
    });
  }
}
