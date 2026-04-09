part of 'add_task_cubit.dart';

enum AddTaskStatus { initial, loading, success, failed }

extension AddTaskStatusX on AddTaskStatus {
  bool get isAddTaskial => this == AddTaskStatus.initial;
  bool get isLoading => this == AddTaskStatus.loading;
  bool get isSuccess => this == AddTaskStatus.success;
  bool get isFailed => this == AddTaskStatus.failed;
}

final class AddTaskState extends Equatable {
  AddTaskState({
    this.status = AddTaskStatus.initial,
    int? mold,
    int? item,
    String? date,
    String? time,
    DateTime? dateTime,
    int? machine,
    int? category,
    String? pro,
  })  : mold = mold ?? -1,
        item = item ?? -1,
        date = date ?? '',
        dateTime = dateTime ?? DateTime.now(),
        time = time ?? '',
        machine = machine ?? -1,
        category = category ?? 1,
        pro = pro ?? '';

  final AddTaskStatus status;
  final int mold;
  final int item;
  final String date;
  final String time;
  final DateTime dateTime;
  final int machine;
  final int category;
  final String pro;

  AddTaskState copyWith({
    AddTaskStatus? status,
    int? mold,
    int? item,
    String? date,
    String? time,
    DateTime? dateTime,
    int? machine,
    int? category,
    String? pro,
  }) {
    return AddTaskState(
      status: status ?? this.status,
      mold: mold ?? this.mold,
      item: item ?? this.item,
      date: date ?? this.date,
      dateTime: dateTime ?? this.dateTime,
      time: time ?? this.time,
      machine: machine ?? this.machine,
      category: category ?? this.category,
      pro: pro ?? this.pro
    );
  }

  @override
  List<Object> get props =>
      [status, mold, item, date, dateTime, time, machine, category, pro];
}
