import 'package:bloc/bloc.dart';
import 'package:chat_application/domain/entities/file_entity.dart';
import 'package:chat_application/domain/entities/file_param.dart';
import 'package:chat_application/domain/usecases/uploade_file.dart';
import 'package:chat_application/main.dart';
import 'package:flutter/material.dart';

import '../../../common/utilities/convert_left_to_error_message.dart';

part 'uploade_file_state.dart';

class UploadFileCubit extends Cubit<UploadFileState> {
  final UploadeFile uploadFile;
  UploadFileCubit(this.uploadFile) : super(UploadFileInitial());

  uploadAttachment({
    required BuildContext context,
    required String fileName,
    required String filePath,
    required String tmpName,
  }) async {
    emit(UploadFileLoading());
    final uploadResponse = await uploadFile
        .call(FileParam(name: fileName, url: filePath, ext: tmpName));
    uploadResponse.fold((l) {
      final msg = convertLeftToErrorMessage(context, error: l);
      emit(UploadFileError(message: msg));
    }, (fileEntity) {
      emit(UploadFileInitial());
      emit(UploadFileSuccessfully(file: fileEntity));
    });
  }
}
