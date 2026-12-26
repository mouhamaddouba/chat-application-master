import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';

class EmojiCubit extends Cubit<TextEditingController?> {
  EmojiCubit() : super(null);

  void openEmoji({required TextEditingController controller}) {
    print('true');
    emit(controller);
  }

  void closeEmoji() {
    print('false');
    emit(null);
  }
}
