import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/user_repository.dart';

import '../../../models/role.dart';

part 'role_state.dart';

class RoleCubit extends Cubit<RoleState> {
  RoleCubit() : super(RoleState());

  final _repo = UserRepository();

  Future<void> getRoles() async {
    emit(state.copyWith(status: RoleStatus.loading));
    try {
      final response = await _repo.getUserRoleR();
      final list = response.data as List<Role>;

      if (response.statusCode == 200) {
        emit(state.copyWith(status: RoleStatus.success, roles: list));
      } else {
        emit(state.copyWith(status: RoleStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: RoleStatus.failed));
    }
  }
}
