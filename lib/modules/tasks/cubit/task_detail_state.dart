part of 'task_detail_cubit.dart';

enum TaskDetailStatus { initial, loading, success, failed }

enum TaskEditStatus { initial, loading, success, failed }

extension TaskDetailStatusX on TaskDetailStatus {
  bool get isInitial => this == TaskDetailStatus.initial;
  bool get isLoading => this == TaskDetailStatus.loading;
  bool get isSuccess => this == TaskDetailStatus.success;
  bool get isFailed => this == TaskDetailStatus.failed;
}

extension TaskEditStatusX on TaskEditStatus {
  bool get isInitial => this == TaskEditStatus.initial;
  bool get isLoading => this == TaskEditStatus.loading;
  bool get isSuccess => this == TaskEditStatus.success;
  bool get isFailed => this == TaskEditStatus.failed;
}

final class TaskDetailState extends Equatable {
  TaskDetailState({
    this.status = TaskDetailStatus.initial,
    this.editStatus = TaskEditStatus.initial,
    this.errorMessage = '',
    bool? isSnoozed,
    Task? task, 
  })  : task = task ?? Task(),
        isSnoozed = isSnoozed ?? false;

  final TaskDetailStatus status;
  final TaskEditStatus editStatus;
  final bool isSnoozed;
  final Task task;
  final String errorMessage;

  TaskDetailState copyWith({
    TaskDetailStatus? status,
    TaskEditStatus? editStatus,
    bool? isSnoozed,
    Task? task, 
    String? errorMessage,
  }) {
    return TaskDetailState(
      status: status ?? this.status,
      editStatus: editStatus ?? this.editStatus,
      isSnoozed: isSnoozed ?? this.isSnoozed,
      task: task ?? this.task,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object> get props => [status, task, isSnoozed, editStatus];
}
