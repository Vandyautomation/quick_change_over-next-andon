import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'prep_subtask_state.dart';

class PrepSubtaskCubit extends Cubit<PrepSubtaskState> {
  PrepSubtaskCubit() : super(PrepSubtaskState());

  void initiate({required List<String> checkNames}) async {
    List<bool> checks = [];

    for (var i = 0; i < checkNames.length; i++) {
      checks.add(false);
    }
    emit(state.copyWith(
        check: checks,
        checkNames: checkNames,
        status: PrepSubtaskStatus.initiated));
  }

  void changeCheck(bool value, int index) async {
    emit(state.copyWith(status: PrepSubtaskStatus.loading));
    List<bool> checks = state.check;
    checks[index] = value;
    emit(state.copyWith(check: checks, status: PrepSubtaskStatus.initiated));
  }
}
