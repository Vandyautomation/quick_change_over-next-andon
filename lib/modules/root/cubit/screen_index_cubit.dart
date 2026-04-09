import 'package:bloc/bloc.dart';

part 'screen_index_state.dart';

class ScreenIndexCubit extends Cubit<ScreenIndexState> {
  ScreenIndexCubit() : super(ScreenIndexState());

  void changeIndex(int index) {
    emit(state.copyWith(index: index));
  }
}
