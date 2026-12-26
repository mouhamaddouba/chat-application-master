import 'package:bloc/bloc.dart';
import 'package:chat_application/main.dart';
import 'package:chat_application/presentation/cubits/current_screen/current_screen_cubit.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../common/utilities/notification_service.dart';
import '../cubit/get_current_life_cycle_state_cubit.dart';


class PlaySoundCubit extends Cubit<int> {
  CurrentScreenCubit currentScreenCubit;
  AudioPlayer player;
  GetCurrentLifeCycleStateCubit lifeCycleStateCubit;
  PlaySoundCubit({required this.currentScreenCubit, required this.player ,required this.lifeCycleStateCubit})
      : super(0);

  Future<void> playMessageSound({required String chatId ,required BuildContext context}) async {
    if(lifeCycleStateCubit.state == AppLifecycleState.resumed)
    {
      if (currentScreenCubit.number == chatId) {
      await player.setAsset('assets/sounds/inside_chat.mp3');
      player.play();
       logger.e('resumed and inside sound');
    } 
    else{
      NotificationService.notificationPlay(context);
       await player.setAsset('assets/sounds/outside_chat.mp3');
      player.play();
      logger.e('resumed and outside sound');
    }
    }
   else {
      NotificationService.notificationPlay(context);
      await player.setAsset('assets/sounds/outside_chat.mp3');
      player.play();
      logger.e('paused and outside sound');
    }
  }
}
