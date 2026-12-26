part of 'edit_discussion_cubit.dart';

@immutable
 abstract class EditDiscussionState {}
class EditDiscussionInitial extends EditDiscussionState {}
class EditDiscussionLoading extends EditDiscussionState {}
class EditDiscussionError extends EditDiscussionState {
  final String message;

  EditDiscussionError({required this.message});}
class EditDiscussionSuccessfully extends EditDiscussionState {}