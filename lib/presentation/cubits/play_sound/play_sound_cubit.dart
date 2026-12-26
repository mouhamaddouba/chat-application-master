import 'package:bloc/bloc.dart';
import 'package:chat_application/di/git_it.dart';
import 'package:chat_application/main.dart';
import 'package:chat_application/presentation/cubits/current_screen/current_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';

import '../../../common/utilities/notification_service.dart';
import '../cubit/get_current_life_cycle_state_cubit.dart';

/// Plays the app's short sounds and raises a notification when a new
/// discussion arrives outside the open chat.
class PlaySoundCubit extends Cubit<int> {
  CurrentScreenCubit currentScreenCubit;
  AudioPlayer player;
  GetCurrentLifeCycleStateCubit lifeCycleStateCubit;

  PlaySoundCubit(
      {required this.currentScreenCubit,
      required this.player,
      required this.lifeCycleStateCubit})
      : super(0);

  Future<void> _play(String asset) async {
    if (isTestMode) return;
    try {
      await player.setAsset(asset);
      await player.play();
    } catch (e) {
      logger.w('Sound failed: $e');
    }
  }

  /// like_disc, close_disc, archive_disc, inside_chat, outside_chat
  Future<void> playEffect(String name) => _play('assets/sounds/$name.mp3');

  Future<void> playMessageSound(
      {required String chatId, BuildContext? context}) async {
    final inForeground =
        lifeCycleStateCubit.state == AppLifecycleState.resumed;
    if (inForeground && currentScreenCubit.number == chatId) {
      await _play('assets/sounds/inside_chat.mp3');
      return;
    }
    NotificationService.notificationPlay();
    await _play('assets/sounds/outside_chat.mp3');
  }
}
