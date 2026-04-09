part of 'timer_bloc.dart';

sealed class TimerEvent {
  const TimerEvent();
}

final class TimerStarted extends TimerEvent {
  const TimerStarted({required this.seconds, required this.minutes});
  final int seconds;
  final int minutes;
}

final class TimerBackwards extends TimerEvent {
  const TimerBackwards({required this.seconds, required this.minutes});
  final int seconds;
  final int minutes;
}

final class TimerPaused extends TimerEvent {
  const TimerPaused();
}

final class TimerResumed extends TimerEvent {
  const TimerResumed();
}

class TimerReset extends TimerEvent {
  const TimerReset();
}

class _SecondTicked extends TimerEvent {
  const _SecondTicked({required this.seconds});
  final int seconds;
}

class _TickedBackwards extends TimerEvent {
  const _TickedBackwards({required this.seconds});
  final int seconds;
}

class _MinuteBackward extends TimerEvent {
  const _MinuteBackward({required this.second, required this.minute});
  final int second;
  final int minute;
}

class _MinuteForward extends TimerEvent {
  const _MinuteForward({required this.second, required this.minute});
  final int second;
  final int minute;
}
