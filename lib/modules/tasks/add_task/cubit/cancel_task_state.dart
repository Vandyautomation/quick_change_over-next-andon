part of 'cancel_task_cubit.dart';

enum CancelTaskStatus { initial, loading, success, failed }

extension CancelTaskStatusX on CancelTaskStatus {
  bool get isCancelTaskial => this == CancelTaskStatus.initial;
  bool get isLoading => this == CancelTaskStatus.loading;
  bool get isSuccess => this == CancelTaskStatus.success;
  bool get isFailed => this == CancelTaskStatus.failed;
}

final class CancelTaskState extends Equatable {
  const CancelTaskState({
    this.status = CancelTaskStatus.initial,
  });

  final CancelTaskStatus status;

  CancelTaskState copyWith({CancelTaskStatus? status}) {
    return CancelTaskState(status: status ?? this.status);
  }

  @override
  List<Object> get props => [status];
}
