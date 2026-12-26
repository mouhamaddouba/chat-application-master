import 'package:bloc/bloc.dart';
import 'package:chat_application/domain/entities/no_params.dart';
import 'package:chat_application/domain/usecases/change_font_size.dart';
import 'package:chat_application/domain/usecases/get_preferred_font_size.dart';

class FontCubit extends Cubit<double> {
  final GetPreferredFontSize getPreferredFont;
  final ChangeFontSize updateFont;

  FontCubit({required this.getPreferredFont, required this.updateFont})
      : super(1.1);

  Future<void> onChangeFontSize(double textSize) async {
    await updateFont(textSize);
    loadPreferredFontSize();
  }

  Future<void> loadPreferredFontSize() async {
    final response = await getPreferredFont(NoParams());
    emit(
      response.fold(
        (l) => 1.1,
        (r) => r,
      ),
    );
  }
}
