part of 'add_user_cubit.dart';

enum AddUserStatus { initial, loading, success, failed }

extension AddUserStatusX on AddUserStatus {
  bool get isAddUserial => this == AddUserStatus.initial;
  bool get isLoading => this == AddUserStatus.loading;
  bool get isSuccess => this == AddUserStatus.success;
  bool get isFailed => this == AddUserStatus.failed;
}

final class AddUserState extends Equatable {
  AddUserState({
    this.status = AddUserStatus.initial,
    Role? role,
    String? name,
    String? email,
    String? password,
  })  : name = name ?? '',
        role = role ?? Role(),
        email = email ?? '',
        password = password ?? '';

  final AddUserStatus status;
  final Role role;
  final String name;
  final String email;
  final String password;

  AddUserState copyWith({
    AddUserStatus? status,
    Role? role,
    String? name,
    String? email,
    String? password,
  }) {
    return AddUserState(
      status: status ?? this.status,
      role: role ?? this.role,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }

  @override
  List<Object> get props => [status, role, name, email, password];
}
