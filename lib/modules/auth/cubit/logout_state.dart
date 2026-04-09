part of 'logout_cubit.dart';

enum LogoutStatus { initial, loading, success, failed }

extension LogoutStatusX on LogoutStatus {
  bool get isInitial => this == LogoutStatus.initial;
  bool get isLoading => this == LogoutStatus.loading;
  bool get isSuccess => this == LogoutStatus.success;
  bool get isFailed => this == LogoutStatus.failed;
}

final class LogoutState extends Equatable {
  const LogoutState({
    this.logoutStatus = LogoutStatus.initial,
  });

  final LogoutStatus logoutStatus;

  LogoutState copyWith({
    LogoutStatus? logoutStatus,
  }) {
    return LogoutState(
      logoutStatus: logoutStatus ?? this.logoutStatus,
    );
  }

  @override
  List<Object> get props => [logoutStatus];
}
