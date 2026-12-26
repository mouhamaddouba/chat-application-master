import 'package:bloc/bloc.dart';
import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart';

/// Light, dark or follow the system. Saved on the device.
class AppearanceCubit extends Cubit<ThemeMode> {
  AppearanceCubit() : super(ThemeMode.light);

  static const _box = 'appearance';

  Future<void> load() async {
    try {
      final box = await Hive.openBox<String>(_box);
      emit(_parse(box.get('mode')));
    } catch (_) {}
  }

  Future<void> set(ThemeMode mode) async {
    emit(mode);
    try {
      final box = await Hive.openBox<String>(_box);
      await box.put('mode', mode.name);
    } catch (_) {}
  }

  static ThemeMode _parse(String? v) => switch (v) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      };
}
