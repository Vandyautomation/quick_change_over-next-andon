part of 'task_cubit.dart';

enum TaskPaginationStatus { initial, loading }

enum TaskStatus { initial, loading, success, failed }

extension TaskStatusX on TaskStatus {
  bool get isTaskial => this == TaskStatus.initial;
  bool get isLoading => this == TaskStatus.loading;
  bool get isSuccess => this == TaskStatus.success;
  bool get isFailed => this == TaskStatus.failed;
}

extension TaskPaginationStatusX on TaskPaginationStatus {
  bool get isTaskial => this == TaskPaginationStatus.initial;
  bool get isLoading => this == TaskPaginationStatus.loading;
}

final class TaskState extends Equatable {
  TaskState({
    this.status = TaskStatus.initial,
    this.paginationStatus = TaskPaginationStatus.initial,
    List<Task>? taskList,
    int? page,
  })  : taskList = taskList ?? [],
        page = page ?? 1;

  final TaskStatus status;
  final TaskPaginationStatus paginationStatus;
  final List<Task> taskList;
  final int page;

  TaskState copyWith({
    TaskStatus? status,
    TaskPaginationStatus? paginationStatus,
    List<Task>? taskList,
    int? page,
  }) {
    return TaskState(
      status: status ?? this.status,
      paginationStatus: paginationStatus ?? this.paginationStatus,
      taskList: taskList ?? this.taskList,
      page: page ?? this.page,
    );
  }

  @override
  List<Object> get props => [status, paginationStatus, taskList, page];
}
