part of 'uploade_file_cubit.dart';

@immutable
abstract class UploadFileState {}

class UploadFileInitial extends UploadFileState {}

class UploadFileLoading extends UploadFileState {}

class UploadFileError extends UploadFileState {
  final String message;

  UploadFileError({required this.message});
}

class UploadFileSuccessfully extends UploadFileState {
  final FileEntity file;

  UploadFileSuccessfully({required this.file});
}
