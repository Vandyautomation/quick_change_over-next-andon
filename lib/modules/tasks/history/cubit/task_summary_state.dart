part of 'task_summary_cubit.dart';

enum TaskSummaryStatus { initial, loading, success, failed }

extension TaskSummaryStatusX on TaskSummaryStatus {
  bool get isTaskSummaryial => this == TaskSummaryStatus.initial;
  bool get isLoading => this == TaskSummaryStatus.loading;
  bool get isSuccess => this == TaskSummaryStatus.success;
  bool get isFailed => this == TaskSummaryStatus.failed;
}

final class TaskSummaryState extends Equatable {
  TaskSummaryState({
    this.status = TaskSummaryStatus.initial,
    TaskSummary? taskSummary,
  }) : taskSummary = taskSummary ?? TaskSummary();

  final TaskSummaryStatus status;
  final TaskSummary taskSummary;

  TaskSummaryState copyWith({
    TaskSummaryStatus? status,
    TaskSummary? taskSummary,
  }) {
    return TaskSummaryState(
      status: status ?? this.status,
      taskSummary: taskSummary ?? this.taskSummary,
    );
  }

  @override
  List<Object> get props => [status, taskSummary];
}
