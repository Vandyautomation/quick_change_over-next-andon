part of 'mqtt_cubit.dart';

enum MqttStatus { initial, loading, success, failed }

extension MqttStatusX on MqttStatus {
  bool get isInitial => this == MqttStatus.initial;
  bool get isLoading => this == MqttStatus.loading;
  bool get isSuccess => this == MqttStatus.success;
  bool get isFailed => this == MqttStatus.failed;
}

final class MqttState extends Equatable {
  const MqttState({
    this.mqttStatus = MqttStatus.initial,
  });

  final MqttStatus mqttStatus;

  MqttState copyWith({
    MqttStatus? mqttStatus,
  }) {
    return MqttState(
      mqttStatus: mqttStatus ?? this.mqttStatus,
    );
  }

  @override
  List<Object> get props => [mqttStatus];
}
