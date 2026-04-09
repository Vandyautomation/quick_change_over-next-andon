import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:quick_change_over/models/base_response.dart';
import 'package:quick_change_over/models/user.dart';
import 'package:quick_change_over/repositories/auth_repository.dart';

import '../../../utils/constant.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginState());

  final repo = AuthRepository();

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(loginStatus: LoginStatus.loading));
    try {
      final response = await repo.login(email, password);
      if (response.statusCode == 200) {
        final user = response.data as User;

        emit(state.copyWith(
            loginStatus: LoginStatus.success, user: user, response: response));
      } else if ( response.statusCode == null) {
        final user = response.data as User;

        emit(state.copyWith(
            loginStatus: LoginStatus.success, user: user, response: response));
      } else {
        emit(state.copyWith(
            loginStatus: LoginStatus.failed, response: response));
      }
    } catch (e) {
      emit(state.copyWith(
          loginStatus: LoginStatus.failed,
          response: BaseResponse(message: e.toString())));
    }
  }

  Future<void> checkLogin() async {
    emit(state.copyWith(loginStatus: LoginStatus.loading));
    final box = await Hive.openLazyBox(boxUser);

    final token = await box.get(kToken);
    final user = await box.get(kUserData);

    if (token != null) {
      emit(state.copyWith(loginStatus: LoginStatus.success, user: user));
    } else {
      emit(state.copyWith(loginStatus: LoginStatus.failed));
    }
  }
}
