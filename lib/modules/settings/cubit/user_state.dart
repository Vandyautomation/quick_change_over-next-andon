part of 'user_cubit.dart';

enum UserStatus { initial, loading, success, failed }

enum UserPaginationStatus { initial, loading }

enum UserUpdateStatus { initial, loading, updated, failed }

extension UserPaginationStatusX on UserPaginationStatus {
  bool get isInitial => this == UserPaginationStatus.initial;
  bool get isLoading => this == UserPaginationStatus.loading;
}

extension UserStatusX on UserStatus {
  bool get isInitial => this == UserStatus.initial;
  bool get isLoading => this == UserStatus.loading;
  bool get isSuccess => this == UserStatus.success;
  bool get isFailed => this == UserStatus.failed;
}

extension UserUpdateStatusX on UserUpdateStatus {
  bool get isInitial => this == UserUpdateStatus.initial;
  bool get isUpdated => this == UserUpdateStatus.updated;
  bool get isLoading => this == UserUpdateStatus.loading;
  bool get isFailed => this == UserUpdateStatus.failed;
}

final class UserState extends Equatable {
  UserState({
    this.userStatus = UserStatus.initial,
    this.paginationStatus = UserPaginationStatus.initial,
    this.updateStatus = UserUpdateStatus.initial,
    this.user,
    List<User>? userList,
    int? page,
  })  : userList = userList ?? [],
        page = page ?? 1;

  final UserStatus userStatus;
  final UserPaginationStatus paginationStatus;
  final UserUpdateStatus updateStatus;
  final User? user;
  final List<User> userList;
  final int page;

  UserState copyWith({
    UserStatus? userStatus,
    UserPaginationStatus? paginationStatus,
    UserUpdateStatus? updateStatus,
    User? user,
    List<User>? userList,
    int? page,
  }) {
    return UserState(
      userStatus: userStatus ?? this.userStatus,
      paginationStatus: paginationStatus ?? this.paginationStatus,
      updateStatus: updateStatus ?? this.updateStatus,
      user: user ?? this.user,
      userList: userList ?? this.userList,
      page: page ?? this.page,
    );
  }

  @override
  List<Object> get props =>
      [userStatus, paginationStatus, updateStatus, userList, page];
}
