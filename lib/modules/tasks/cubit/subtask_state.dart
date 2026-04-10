part of 'subtask_cubit.dart';

enum SubtaskStatus { initial, loading, success, failed }

extension SubtaskStatusX on SubtaskStatus {
  bool get isInitial => this == SubtaskStatus.initial;
  bool get isLoading => this == SubtaskStatus.loading;
  bool get isSuccess => this == SubtaskStatus.success;
  bool get isFailed => this == SubtaskStatus.failed;
}

final class SubtaskState extends Equatable {
  const SubtaskState({
    this.status = SubtaskStatus.initial,
  });

  final SubtaskStatus status;

  SubtaskState copyWith({
    SubtaskStatus? status,
  }) {
    return SubtaskState(status: status ?? this.status);
  }

  @override
  List<Object> get props => [status];
}
