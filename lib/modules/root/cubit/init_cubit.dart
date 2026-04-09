import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:quick_change_over/models/user.dart';
import 'package:quick_change_over/repositories/main_repository.dart';

part 'init_state.dart';

class InitCubit extends Cubit<InitState> {
  InitCubit() : super(InitState());

  final _localDbRepository = MainRepository();

  Future<void> init() async {
    emit(state.copyWith(status: InitStatus.loading));

    try {
      final response = await _localDbRepository.init();

      if (response.statusCode == 1) {
        registerHiveAdapter();
        emit(state.copyWith(status: InitStatus.success));
      } else {
        emit(state.copyWith(status: InitStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: InitStatus.failed));
    }
  }

  void registerHiveAdapter() {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserAdapter());
    }
  }
}
