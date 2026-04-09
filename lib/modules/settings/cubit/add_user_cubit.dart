import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/user_repository.dart';

import '../../../models/role.dart';

part 'add_user_state.dart';

class AddUserCubit extends Cubit<AddUserState> {
  AddUserCubit() : super(AddUserState());

  final _repo = UserRepository();

  Future<void> addUser(
      {required String name,
      required String email,
      required String password}) async {
    emit(state.copyWith(status: AddUserStatus.loading));
    try {
      final response = await _repo.addUserR(
        roleId: state.role.id,
        name: name,
        email: email,
        password: password,
      );

      if (response.statusCode == 200) {
        emit(state.copyWith(status: AddUserStatus.success));
      } else {
        emit(state.copyWith(status: AddUserStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: AddUserStatus.failed));
    }
  }

  Future<void> editUser({
    required String uuid,
    String? name,
    String? email,
    String? password,
  }) async {
    emit(state.copyWith(status: AddUserStatus.loading));
    try {
      final response = await _repo.editUserR(
        uuid: uuid,
        name: name,
        email: email,
        password: password,
        roleId: state.role.id,
      );

      if (response.statusCode == 200) {
        emit(state.copyWith(status: AddUserStatus.success));
      } else {
        emit(state.copyWith(status: AddUserStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: AddUserStatus.failed));
    }
  }

  void addRole({required Role role}) {
    emit(state.copyWith(role: role));
  }

  void addName(String name) {
    emit(state.copyWith(name: name));
  }

  void addEmail(String email) {
    emit(state.copyWith(email: email));
  }

  void addPassword(String password) {
    emit(state.copyWith(password: password));
  }
}
