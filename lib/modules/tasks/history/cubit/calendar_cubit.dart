import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:table_calendar/table_calendar.dart';

part 'calendar_state.dart';

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit() : super(CalendarState());

  void initialDate(DateTime time) {
    emit(state.copyWith(
        status: CalendarStatus.initial,
        chosenDate: DateTime(time.year, time.month, time.day)));
  }

  void changeChosenDate(DateTime dateTime) {
    emit(state.copyWith(status: CalendarStatus.changed, chosenDate: dateTime));
  }

  void changeCalendarFormat(CalendarFormat format) {
    emit(state.copyWith(calendarFormat: format));
  }
}
