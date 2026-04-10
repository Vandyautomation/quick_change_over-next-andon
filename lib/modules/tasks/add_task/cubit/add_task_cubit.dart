import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/task_repository.dart';
import 'package:quick_change_over/utils/custom_toast.dart';

part 'add_task_state.dart';

class AddTaskCubit extends Cubit<AddTaskState> {
  AddTaskCubit() : super(AddTaskState());

  final _repo = TaskRepository();

  Future<void> addTask() async {
    emit(state.copyWith(status: AddTaskStatus.loading));
    try {
      final response = await _repo.addTaskR(
        moldId: state.mold,
        itemId: state.item,
        machineId: state.machine,
        categoryId: state.category,
        date: '${state.date} ${state.time}',
        pro: state.pro ?? 'Ups and Downs of Printing',
      );

      if (response.statusCode == 200) {
        emit(state.copyWith(status: AddTaskStatus.success));
      } else {
        String err = response.message as String;
        if (err.contains('The start at must be a date')) {
          CustomToast.showToastError(
              'Make sure the selected time is not earlier than the current time.');
        } else {
          CustomToast.showToastError(
              'An error occurred, please check the data you entered or try again later');
        }
        emit(state.copyWith(status: AddTaskStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: AddTaskStatus.failed));
    }
  }

  Future<void> editTask(String taskId) async {
    emit(state.copyWith(status: AddTaskStatus.loading));
    try {
      final response = await _repo.editTaskR(
        taskId: taskId,
        moldId: state.mold,
        itemId: state.item,
        machineId: state.machine,
        categoryId: state.category,
        date: '${state.date} ${state.time}',
        pro: state.pro
      );

      if (response.statusCode == 200) {
        emit(state.copyWith(status: AddTaskStatus.success));
      } else {
        String err = response.message as String;
        if (err.contains('The start at must be a date')) {
          CustomToast.showToastError(
              'Make sure the selected time is not earlier than the current time.');
        } else {
          CustomToast.showToastError(
              'An error occurred, please check the data you entered or try again later');
        }
        emit(state.copyWith(status: AddTaskStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: AddTaskStatus.failed));
    }
  }

  void initiateAll(
      {required int moldId,
      required int itemId,
      required int categoryId,
      required int machineId,
      required String date,
      required DateTime dateTime,
      required String time,
      String? pro,}) {
    emit(state.copyWith(
        mold: moldId,
        item: itemId,
        machine: machineId,
        date: date,
        dateTime: dateTime,
        time: '$time:00',
        category: categoryId,
        pro: pro));
  }

  void addMold(int id) {
    emit(state.copyWith(mold: id));
  }

  void addItem(int id) {
    emit(state.copyWith(item: id));
  }

  void addMachine(int id) {
    emit(state.copyWith(machine: id));
  }

  void addDate(String date, DateTime dateTime) {
    emit(state.copyWith(date: date, dateTime: dateTime));
  }

  void addTime(String time) {
    emit(state.copyWith(time: '$time:00'));
  }

  void changeCategory(int categoryId) {
    emit(state.copyWith(category: categoryId));
  }

  void addPro(String pro) {
    emit(state.copyWith(pro: pro));
  }
}
