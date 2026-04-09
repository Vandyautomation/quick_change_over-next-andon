part of 'calendar_cubit.dart';

enum CalendarStatus { initial, changed }

extension CalendarStatusX on CalendarStatus {
  bool get isInitial => this == CalendarStatus.initial;
  bool get isChanged => this == CalendarStatus.changed;
}

final class CalendarState extends Equatable {
  CalendarState({
    this.status = CalendarStatus.initial,
    DateTime? chosenDate,
    CalendarFormat? calendarFormat,
  })  : chosenDate = chosenDate ??
            DateTime(
                DateTime.now().year, DateTime.now().month, DateTime.now().day),
        calendarFormat = calendarFormat ?? CalendarFormat.twoWeeks;

  final CalendarStatus status;
  final DateTime chosenDate;
  final CalendarFormat calendarFormat;

  CalendarState copyWith({
    CalendarStatus? status,
    DateTime? chosenDate,
    CalendarFormat? calendarFormat,
  }) {
    return CalendarState(
      status: status ?? this.status,
      chosenDate: chosenDate ?? this.chosenDate,
      calendarFormat: calendarFormat ?? this.calendarFormat,
    );
  }

  @override
  List<Object> get props => [status, chosenDate, calendarFormat];
}
