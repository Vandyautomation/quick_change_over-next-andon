import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'password_state.dart';

class PasswordCubit extends Cubit<PasswordState> {
  PasswordCubit() : super(const PasswordState());

  void changeObscure(bool obscure) {
    emit(state.copyWith(
        obscureStatus: obscure ? ObscureStatus.hidden : ObscureStatus.visible));
  }
}
