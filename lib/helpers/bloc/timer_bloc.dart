import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../ticker.dart';
part 'timer_event.dart';
part 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  final Ticker _ticker;
  // final Minuter _minuter;

  StreamSubscription<int>? _tickerSubscription;
  // StreamSubscription<int>? _minuterSubscription;

  TimerBloc({required Ticker ticker, required int duration})
      : _ticker = ticker,
        // _minuter = minuter,
        super(TimerInitial(duration * 60, duration)) {
    on<TimerStarted>(_onStarted);
    on<_SecondTicked>(_onTicked);
    on<TimerBackwards>(_onStartedBackwards);
    on<_TickedBackwards>(_onTickedBackwards);
    on<_MinuteForward>(_onMinuteForward);
    on<_MinuteBackward>(_onMinuteBackward);
    // on<_MinuteTicked>(_onMinuteTicked);
  }

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    // _minuterSubscription?.cancel();
    return super.close();
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    emit(TimerRunInProgress(event.seconds, event.minutes));
    _tickerSubscription?.cancel();
    // _minuterSubscription?.cancel();
    _tickerSubscription = _ticker
        .tick(ticks: event.seconds)
        .listen((sec) => add(_SecondTicked(seconds: sec)));
    // _minuterSubscription = _minuter
    //     .tick(ticks: event.minutes)
    //     .listen((min) => add(_MinuteTicked(minutes: min)));
  }

  void _onStartedBackwards(TimerBackwards event, Emitter<TimerState> emit) {
    emit(TimerRunBackwards(event.seconds, event.minutes));
    _tickerSubscription?.cancel();
    // _minuterSubscription?.cancel();
    _tickerSubscription =
        _ticker.tick(ticks: 21600 - event.seconds).listen((sec) {
      add(_TickedBackwards(seconds: sec));
    });
    // _minuterSubscription = _minuter
    //     .tick(ticks: event.minutes)
    //     .listen((min) => add(_MinuteTicked(minutes: min)));
  }

  void _onTicked(_SecondTicked event, Emitter<TimerState> emit) {
    var min = ((event.seconds / 60) % 60).floor();
    var secPerMin = (event.seconds % 60).floor();

    if (event.seconds > 0) {
      if (secPerMin < 1) {
        add(_MinuteForward(second: event.seconds, minute: min));
      }
      emit(TimerRunInProgress(event.seconds, min));
    } else {
      add(const TimerBackwards(seconds: 0, minutes: 0));
    }
  }

  void _onTickedBackwards(_TickedBackwards event, Emitter<TimerState> emit) {
    var secPerMin = (event.seconds % 60).floor();
    if (secPerMin < 1) {
      add(_MinuteBackward(second: event.seconds, minute: state.minute + 1));
    }
    emit(TimerRunBackwards(event.seconds, state.minute));
  }

  void _onMinuteForward(_MinuteForward event, Emitter<TimerState> emit) {
    emit(TimerRunInProgress(event.second, event.minute));
  }

  void _onMinuteBackward(_MinuteBackward event, Emitter<TimerState> emit) {
    if (event.minute <= 60) {
      emit(TimerRunComplete(event.second, event.minute));
    }
  }
}
