import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'package:quick_change_over/models/user_sub_task.dart';
import 'package:quick_change_over/repositories/task_repository.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../models/task.dart';

part 'subtask_state.dart';

class SubtaskCubit extends Cubit<SubtaskState> {
  SubtaskCubit() : super(SubtaskState());

  final _repo = TaskRepository();

  Future<void> startSubtask({
    required String subtaskUuid,
    required bool isPreparation,
    required int roleId,
    required int subtaskId,
    required int timeNotif,
    required int additionalTime,
    required int userId,
  }) async {
    emit(state.copyWith(status: SubtaskStatus.loading));
    try {
      final response = await _repo.startSubtaskR(subtaskUuid: subtaskUuid, userId: userId);

      if (response.statusCode == 200) {
        if (isPreparation) {
          emit(state.copyWith(status: SubtaskStatus.success));
          emit(state.copyWith(status: SubtaskStatus.initial));
        } else {
          final date = DateTime.now().add(Duration(minutes: timeNotif));
          var dateC = DateFormat('yyyy-MM-dd HH:mm:ss').format(date);

          storeNotif(
            notifType: 1,
            roleId: roleId,
            subtaskId: subtaskId,
            notifyAt: dateC,
            additionalTime: additionalTime,
          );
        }
      } else {
        emit(state.copyWith(status: SubtaskStatus.failed));
        emit(state.copyWith(status: SubtaskStatus.initial));
      }
    } catch (e) {
      emit(state.copyWith(status: SubtaskStatus.failed));
      emit(state.copyWith(status: SubtaskStatus.initial));
    }
  }

  Future<void> endSubtask({
    required String taskUuid,
    required String subtaskUuid,
    required List<UserSubTask> thisSubtaskParallel,
    required bool isPreparation,
    required List<int> roleId,
    required List<int> nextSubtaskId,
    required int timeNotif,
    required String startTime,
    required int additionalTime,
  }) async {
    emit(state.copyWith(status: SubtaskStatus.loading));
    try {
      final response = await _repo.endSubtaskR(subtaskUuid: subtaskUuid);

      if (response.statusCode == 200) {
        if (isPreparation) {
          emit(state.copyWith(status: SubtaskStatus.success));
          emit(state.copyWith(status: SubtaskStatus.initial));
        } else {
          if (nextSubtaskId.isNotEmpty) {
            final date =
                DateTime.parse(startTime).add(Duration(minutes: timeNotif));
            //if date < total time + additional time
            if (DateTime.now().isBefore(date)) {
              final now1min = DateTime.now().add(const Duration(minutes: 1));
              var dateC = DateFormat('yyyy-MM-dd HH:mm:ss').format(now1min);
              for (int i = 0; i < nextSubtaskId.length; i++) {
                //if more than 1 means paralel
                bool isAllEnded = true;
                if (thisSubtaskParallel.isNotEmpty) {
                  for (var element in thisSubtaskParallel) {
                    if (element.endedAt.isEmptyOrNull) {
                      isAllEnded = false;
                      break;
                    } else {
                      isAllEnded = true;
                    }
                  }
                } else {
                  isAllEnded = true;
                }

                if (isAllEnded) {
                  storeNotif(
                    notifType: 0,
                    roleId: roleId[i],
                    subtaskId: nextSubtaskId[i],
                    notifyAt: dateC,
                    additionalTime: additionalTime,
                  );
                } else {
                  checkAllSubtaskParallel(
                      taskUuid: taskUuid,
                      roleId: roleId[i],
                      subtaskId: nextSubtaskId[i],
                      subtaskUuid: subtaskUuid,
                      notifyAt: dateC,
                      additionalTime: additionalTime);
                }
              }
            }
          }

          emit(state.copyWith(status: SubtaskStatus.success));
          emit(state.copyWith(status: SubtaskStatus.initial));
        }
      } else {
        emit(state.copyWith(status: SubtaskStatus.failed));
        emit(state.copyWith(status: SubtaskStatus.initial));
      }
    } catch (e) {
      emit(state.copyWith(status: SubtaskStatus.failed));
      emit(state.copyWith(status: SubtaskStatus.initial));
    }
  }

  Future<void> invalidSubtask({
    required String subtaskUuid,
  }) async {
    emit(state.copyWith(status: SubtaskStatus.loading));
    final response = await _repo.invalidSubtaskR(subtaskUuid: subtaskUuid);

    if (response.statusCode == 200) {
      emit(state.copyWith(status: SubtaskStatus.success));
      emit(state.copyWith(status: SubtaskStatus.initial));
    } else {
      emit(state.copyWith(status: SubtaskStatus.failed));
      emit(state.copyWith(status: SubtaskStatus.initial));
    }
  }

  Future<void> updateAdditionalTime({
    required String subtaskUuid,
    required int time,
  }) async {
    final response =
        await _repo.updateAdditionalTime(subtaskUuid: subtaskUuid, time: time);

    if (response.statusCode != 200) {
      CustomToast.showToastError(
          'Terjadi kesalahan saat menambahkan waktu tambahan');
    }
  }

  Future<void> storeNotif({
    required int notifType,
    required int roleId,
    required int subtaskId,
    required String notifyAt,
    required int additionalTime,
  }) async {
    emit(state.copyWith(status: SubtaskStatus.loading));
    try {
      final response = await _repo.storeNotif(
        notifType: notifType,
        roleId: roleId,
        subtaskId: subtaskId,
        notifyAt: notifyAt,
        additionalTime: additionalTime,
      );

      if (response.statusCode == 200) {
        emit(state.copyWith(status: SubtaskStatus.success));
        emit(state.copyWith(status: SubtaskStatus.initial));
      } else {
        emit(state.copyWith(status: SubtaskStatus.failed));
        emit(state.copyWith(status: SubtaskStatus.initial));
      }
    } catch (e) {
      emit(state.copyWith(status: SubtaskStatus.failed));
      emit(state.copyWith(status: SubtaskStatus.initial));
    }
  }

  Future<void> checkAllSubtaskParallel({
    required String taskUuid,
    required int roleId,
    required int subtaskId,
    required String subtaskUuid,
    required String notifyAt,
    required int additionalTime,
  }) async {
    emit(state.copyWith(status: SubtaskStatus.loading));
    final response = await _repo.getTaskDetailR(taskId: taskUuid);

    if (response.statusCode == 200) {
      final task = response.data as Task;
      List<UserSubTask> allThisSubtaskParallel = [];

      var currentSub =
          task.subtasks?.firstWhere((element) => element.uuid == subtaskUuid);

      if (currentSub?.index != null) {
        allThisSubtaskParallel = task.subtasks!
            .where((element) =>
                element.index == currentSub?.index &&
                element.id != currentSub?.id)
            .toList();
      }

      bool isAllEnded = true;
      if (allThisSubtaskParallel.isNotEmpty) {
        for (var element in allThisSubtaskParallel) {
          if (element.endedAt.isEmptyOrNull) {
            isAllEnded = false;
            break;
          } else {
            isAllEnded = true;
          }
        }
      } else {
        isAllEnded = true;
      }

      if (isAllEnded) {
        storeNotif(
            notifType: 0,
            roleId: roleId,
            subtaskId: subtaskId,
            notifyAt: notifyAt,
            additionalTime: additionalTime);
      } else {
        emit(state.copyWith(status: SubtaskStatus.success));
        emit(state.copyWith(status: SubtaskStatus.initial));
      }
    }
  }
}
