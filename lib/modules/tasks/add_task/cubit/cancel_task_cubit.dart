import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/task_repository.dart';

part 'cancel_task_state.dart';

class CancelTaskCubit extends Cubit<CancelTaskState> {
  CancelTaskCubit() : super(CancelTaskState());

  final _repo = TaskRepository();

  Future<void> cancelTask(String uuid) async {
    emit(state.copyWith(status: CancelTaskStatus.loading));
    try {
      final response = await _repo.cancelTask(uuid: uuid);

      if (response.statusCode == 200) {
        emit(state.copyWith(status: CancelTaskStatus.success));
      } else {
        emit(state.copyWith(status: CancelTaskStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: CancelTaskStatus.failed));
    }
  }

  Future<void> deleteTask(String uuid) async {
    emit(state.copyWith(status: CancelTaskStatus.loading));
    try {
      final response = await _repo.deleteTask(uuid: uuid);

      if (response.statusCode == 200) {
        emit(state.copyWith(status: CancelTaskStatus.success));
      } else {
        emit(state.copyWith(status: CancelTaskStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: CancelTaskStatus.failed));
    }
  }
}
