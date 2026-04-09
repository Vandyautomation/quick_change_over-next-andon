import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:quick_change_over/models/user.dart';

import '../../../repositories/user_repository.dart';
import '../../../utils/constant.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit() : super(UserState());

  final _repo = UserRepository();

  Timer? _debounce;

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      initialLoad(search: query);
    });
  }

  Future<void> loadMore({String? search}) async {
    emit(state.copyWith(paginationStatus: UserPaginationStatus.loading));
    await getUserList(page: state.page + 1, search: search);
  }

  Future<void> initialLoad({
    String? search,
  }) async {
    emit(state.copyWith(userStatus: UserStatus.loading));
    await getUserList(page: 1, search: search);
  }

  Future<void> getUserList({
    required int page,
    String? search,
  }) async {
    try {
      final response =
          await _repo.getUserListR(page: page, search: search ?? '');

      if (response.statusCode == 200) {
        final list = response.data as List<User>;
        List<User> currentList = state.userList;

        if (page == 1) {
          currentList = list;
        } else {
          currentList.addAll(list);
        }

        emit(state.copyWith(
            userStatus: UserStatus.success,
            paginationStatus: UserPaginationStatus.initial,
            userList: currentList,
            page: page));
      } else {
        emit(state.copyWith(userStatus: UserStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(userStatus: UserStatus.failed));
    }
  }

  Future<void> deleteUser({required String uuid}) async {
    emit(state.copyWith(updateStatus: UserUpdateStatus.loading));
    try {
      final response = await _repo.deleteUserR(uuid: uuid);

      if (response.statusCode == 200) {
        emit(state.copyWith(updateStatus: UserUpdateStatus.updated));
        emit(state.copyWith(updateStatus: UserUpdateStatus.initial));
      } else {
        emit(state.copyWith(updateStatus: UserUpdateStatus.failed));
        emit(state.copyWith(updateStatus: UserUpdateStatus.initial));
      }
    } catch (e) {
      emit(state.copyWith(updateStatus: UserUpdateStatus.failed));
      emit(state.copyWith(updateStatus: UserUpdateStatus.initial));
    }
  }

  Future<void> checkUser() async {
    emit(state.copyWith(userStatus: UserStatus.loading));
    final box = await Hive.openLazyBox(boxUser);

    final token = await box.get(kToken);
    final user = await box.get(kUserData);

    if (token != null) {
      emit(state.copyWith(userStatus: UserStatus.success, user: user as User));
    } else {
      emit(state.copyWith(userStatus: UserStatus.failed));
    }
  }
}
