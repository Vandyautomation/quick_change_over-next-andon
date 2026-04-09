import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/models/task_summary.dart';
import 'package:quick_change_over/repositories/task_repository.dart';

part 'task_summary_state.dart';

class TaskSummaryCubit extends Cubit<TaskSummaryState> {
  TaskSummaryCubit() : super(TaskSummaryState());

  final _repo = TaskRepository();

  Future<void> getTaskSummary({
    required DateTime date,
  }) async {
    try {
      final response = await _repo.getTaskSummaryR(date: date);

      if (response.statusCode == 200) {
        final data = response.data as TaskSummary;

        emit(state.copyWith(
            status: TaskSummaryStatus.success, taskSummary: data));
      } else {
        emit(state.copyWith(status: TaskSummaryStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: TaskSummaryStatus.failed));
    }
  }
}
