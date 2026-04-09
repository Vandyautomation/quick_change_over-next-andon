import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/category_repository.dart';

import '../../../models/base_response.dart';
import '../../../models/category.dart';
import '../../../models/role.dart';

part 'edit_subtask_state.dart';

class EditSubtaskCubit extends Cubit<EditSubtaskState> {
  EditSubtaskCubit() : super(EditSubtaskState());

  final _repo = CategoryRepository();

  Future<void> editSubtask({
    required String uuid,
    required String name,
    required int standartTime,
    required int roleId,
    required bool isPreparation,
  }) async {
    emit(state.copyWith(subtaskUpdate: SubtaskUpdate.loading));
    try {
      final BaseResponse response = await _repo.editSubtaskCategoryR(
          uuid: uuid,
          name: name,
          standartTime: standartTime,
          roleId: roleId,
          isPreparation: isPreparation);

      if (response.statusCode == 200) {
        emit(state.copyWith(subtaskUpdate: SubtaskUpdate.updated));
      } else {
        emit(state.copyWith(subtaskUpdate: SubtaskUpdate.failed));
      }
    } catch (e) {
      emit(state.copyWith(subtaskUpdate: SubtaskUpdate.failed));
    }
  }

  // Future<void> addSubtask({
  //   required int? index,
  //   required int categoryId,
  //   required String name,
  //   required bool isParallel,
  // }) async {
  //   emit(state.copyWith(subtaskUpdate: SubtaskUpdate.loading));
  //   try {
  //     final BaseResponse response = await _repo.addSubtaskCategoryR(
  //         index: index,
  //         categoryId: categoryId,
  //         name: name,
  //         standartTime: state.duration,
  //         roleId: state.role.id,
  //         isPreparation: state.isPreparation,
  //         isParallel: isParallel);

  //     if (response.statusCode == 200) {
  //       emit(state.copyWith(subtaskUpdate: SubtaskUpdate.updated));
  //     } else {
  //       emit(state.copyWith(subtaskUpdate: SubtaskUpdate.failed));
  //     }
  //   } catch (e) {
  //     emit(state.copyWith(subtaskUpdate: SubtaskUpdate.failed));
  //   }
  // }

  void setEditState(bool isEditing) {
    emit(state.copyWith(
        subtaskEditState:
            isEditing ? SubtaskEditState.editing : SubtaskEditState.initial));
  }

  void setToPreparation(bool isPreparation, int duration) {
    late int dur;
    if (isPreparation) {
      dur = duration * 24 * 60;

      emit(state.copyWith(
          isPreparation: isPreparation, duration: dur, daysDuration: duration));
    } else {
      dur = duration;

      emit(state.copyWith(isPreparation: isPreparation, duration: dur));
    }
  }

  void setPreparationDay(int days) {
    final duration = days * 24 * 60;
    emit(state.copyWith(duration: duration, daysDuration: days));
  }

  void setDuration(int dur) {
    emit(state.copyWith(duration: dur));
  }

  void addRole(Role role) {
    emit(state.copyWith(role: role));
  }
}
