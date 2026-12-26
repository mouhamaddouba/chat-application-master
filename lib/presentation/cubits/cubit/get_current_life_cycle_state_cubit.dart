import 'dart:ui';

import 'package:bloc/bloc.dart';
import 'package:chat_application/main.dart';


class GetCurrentLifeCycleStateCubit extends Cubit<AppLifecycleState> {
  @override
  AppLifecycleState state = AppLifecycleState.detached;
  GetCurrentLifeCycleStateCubit() : super(AppLifecycleState.detached);

  getCurrentState(AppLifecycleState lifeCycleState){
    state = lifeCycleState;
    logger.i(state);
    emit(state);
  }
}
