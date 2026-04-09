import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/auth_repository.dart';
import 'dart:convert';
import 'package:http/http.dart' as http; // Import http library
import 'package:flutter_flavor/flutter_flavor.dart';


part 'logout_state.dart';

class LogoutCubit extends Cubit<LogoutState> {
  LogoutCubit() : super(const LogoutState());

  final repo = AuthRepository();

  Future<void> logout(String? email) async {
    emit(state.copyWith(logoutStatus: LogoutStatus.loading));
    try {
      // final instanceUrl = context.watch<InstanceUrlBloc>().state;
      // await http.post(
      //         // Uri.parse('https://login.dzuliot.my.id/api/Logout'),
      //         // Uri.parse('http://dmksrv02:443/nodered1/api/Logout'),
      //         Uri.parse(FlavorConfig.instance.variables["logoutUrl"]),

              
      //         body: jsonEncode({'email': email}),
      //         headers: {'Content-Type': 'application/json'},
      //     );
      // final response = await repo.logout();
      // if (response.statusCode == 200) {
      //   emit(state.copyWith(logoutStatus: LogoutStatus.success));
      // } else {
      //   emit(state.copyWith(logoutStatus: LogoutStatus.failed));
      // }
      emit(state.copyWith(logoutStatus: LogoutStatus.success));
    } catch (e) {
      emit(state.copyWith(logoutStatus: LogoutStatus.failed));
    }
  }
}
