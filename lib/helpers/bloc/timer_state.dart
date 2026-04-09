part of 'timer_bloc.dart';

sealed class TimerState extends Equatable {
  const TimerState(this.second, this.minute);
  final int second;
  final int minute;

  @override
  List<Object> get props => [second, minute];
}

final class TimerInitial extends TimerState {
  const TimerInitial(super.second, super.minute);

  @override
  String toString() => 'TimerInitial { seconds: $second, minutes: $minute }';
}

final class TimerRunInProgress extends TimerState {
  const TimerRunInProgress(super.second, super.minute);

  @override
  String toString() =>
      'TimerRunInProgress { seconds: $second, minutes: $minute }';
}

final class TimerRunBackwards extends TimerState {
  const TimerRunBackwards(super.second, super.minute);

  @override
  String toString() =>
      'TimerRunBackwards { seconds: $second, minutes: $minute }';
}

final class TimerRunComplete extends TimerState {
  const TimerRunComplete(super.second, super.minute);
}
