import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/mqtt_repository.dart';

part 'mqtt_state.dart';

class MqttCubit extends Cubit<MqttState> {
  MqttCubit() : super(const MqttState());

  final repo = MqttRepository();

  Future<void> setMqtt({required String uuid, required String role}) async {
    emit(state.copyWith(mqttStatus: MqttStatus.loading));

    final baseResponse = await repo.setupMqtt();

    if (baseResponse == 1) {
      emit(state.copyWith(mqttStatus: MqttStatus.success));
    } else {
      emit(state.copyWith(mqttStatus: MqttStatus.failed));
    }
  }
}
