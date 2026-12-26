import 'dart:io';

import 'package:bloc/bloc.dart';

class DiscussionChooseFileCubit extends Cubit<File?> {
  DiscussionChooseFileCubit() : super(null);

  void chooseFile(File? file) {
    emit(file);
  }
}
