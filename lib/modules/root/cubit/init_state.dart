part of 'init_cubit.dart';

enum InitStatus { initial, loading, success, failed }

extension InitStatusX on InitStatus {
  bool get isInitial => this == InitStatus.initial;
  bool get isLoading => this == InitStatus.loading;
  bool get isSuccess => this == InitStatus.success;
  bool get isFailed => this == InitStatus.failed;
}

final class InitState extends Equatable {
  const InitState({
    this.status = InitStatus.initial,
  });

  final InitStatus status;

  InitState copyWith({
    InitStatus? status,
  }) {
    return InitState(
      status: status ?? this.status,
    );
  }

  @override
  List<Object> get props => [status];
}
