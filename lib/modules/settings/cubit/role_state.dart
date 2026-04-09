part of 'role_cubit.dart';

enum RoleStatus { initial, loading, success, failed }

extension RoleStatusX on RoleStatus {
  bool get isRoleial => this == RoleStatus.initial;
  bool get isLoading => this == RoleStatus.loading;
  bool get isSuccess => this == RoleStatus.success;
  bool get isFailed => this == RoleStatus.failed;
}

final class RoleState extends Equatable {
  RoleState({
    this.status = RoleStatus.initial,
    List<Role>? roles,
  }) : roles = roles ?? [];

  final RoleStatus status;
  final List<Role> roles;

  RoleState copyWith({RoleStatus? status, List<Role>? roles}) {
    return RoleState(status: status ?? this.status, roles: roles ?? this.roles);
  }

  @override
  List<Object> get props => [status, roles];
}
