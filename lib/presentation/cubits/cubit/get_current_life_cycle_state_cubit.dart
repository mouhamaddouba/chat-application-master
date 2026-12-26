import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';

/// Whether the app is in the foreground.
class GetCurrentLifeCycleStateCubit extends Cubit<AppLifecycleState> {
  GetCurrentLifeCycleStateCubit() : super(AppLifecycleState.resumed);

  void getCurrentState(AppLifecycleState lifeCycleState) => emit(lifeCycleState);
}
