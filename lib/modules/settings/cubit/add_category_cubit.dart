import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../../models/base_response.dart';
import '../../../models/category.dart';
import '../../../repositories/category_repository.dart';

part 'add_category_state.dart';

class AddCategoryCubit extends Cubit<AddCategoryState> {
  AddCategoryCubit() : super(AddCategoryState());

  final _repo = CategoryRepository();

  Future<void> editCategory(
      {required String uuid, required String name}) async {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));
    try {
      final BaseResponse response =
          await _repo.editCategoryNameR(uuid: uuid, name: name);

      if (response.statusCode == 200) {
        emit(state.copyWith(categoryUpdate: CategoryUpdate.updated));
      } else {
        emit(state.copyWith(categoryUpdate: CategoryUpdate.failed));
      }
    } catch (e) {
      emit(state.copyWith(categoryUpdate: CategoryUpdate.failed));
    }
  }

  Future<void> addCategory({required String name}) async {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));
    try {
      final BaseResponse response = await _repo.addCategoryR(name: name);

      if (response.statusCode == 200) {
        emit(state.copyWith(
            categoryUpdate: CategoryUpdate.updated,
            category: response.data as Category));
      } else {
        emit(state.copyWith(categoryUpdate: CategoryUpdate.failed));
      }
    } catch (e) {
      emit(state.copyWith(categoryUpdate: CategoryUpdate.failed));
    }
  }

  Future<void> getCategoryDetail({required String uuid}) async {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));
    try {
      final BaseResponse response = await _repo.getCategoryDetailR(uuid: uuid);

      if (response.statusCode == 200) {
        final category = response.data as Category;
        List<List<SubTask>> listSubtasks = [];

        var sortedList = category.subTasks!;
        sortedList = sortedList.sortedBy(
          (a, b) => (a.id).compareTo(b.id),
        );

        for (var i = 0; i < sortedList.length; i++) {
          if (sortedList[i].isParallel) {
            List<SubTask> subtasks = [];
            emit(
                state.copyWith(lastParallelIndex: state.lastParallelIndex + 1));
            subtasks = sortedList
                .where((element) => element.index == sortedList[i].index)
                .toList();
            sortedList = sortedList
                .filter((element) => element.index != sortedList[i].index)
                .toList();

            listSubtasks.add(subtasks);
            i = i - 1;
          } else {
            listSubtasks.add([sortedList[i]]);
          }
        }

        emit(state.copyWith(
            categoryUpdate: CategoryUpdate.updated,
            category: category,
            listSubtasks: listSubtasks));
      } else {
        emit(state.copyWith(categoryUpdate: CategoryUpdate.failed));
      }
    } catch (e) {
      emit(state.copyWith(categoryUpdate: CategoryUpdate.failed));
    }
  }

  Future<void> copyFromCategory({required Category category}) async {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));
    try {
      final usedCategoryId = state.category.id;
      List<List<SubTask>> listSubtasks = [];

      var sortedList = category.subTasks!;
      sortedList = sortedList.sortedBy(
        (a, b) => (a.id).compareTo(b.id),
      );

      for (var i = 0; i < sortedList.length; i++) {
        if (sortedList[i].isParallel) {
          List<SubTask> subtasks = [];
          emit(state.copyWith(lastParallelIndex: state.lastParallelIndex + 1));
          subtasks = sortedList
              .where((element) => element.index == sortedList[i].index)
              .toList();
          sortedList = sortedList
              .filter((element) => element.index != sortedList[i].index)
              .toList();

          listSubtasks.add(subtasks);
          i = i - 1;
        } else {
          SubTask sub = sortedList[i];
          sub.categoryId = usedCategoryId;
          listSubtasks.add([sub]);
        }
      }

      emit(state.copyWith(
          categoryUpdate: CategoryUpdate.updated, listSubtasks: listSubtasks));
    } catch (e) {
      emit(state.copyWith(categoryUpdate: CategoryUpdate.failed));
    }
  }

  void addSubtasks({required List<SubTask> subtask}) async {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));
    final list = state.listSubtasks;
    list.add(subtask);
    emit(state.copyWith(
        categoryUpdate: CategoryUpdate.updated, listSubtasks: list));
  }

  void addSubtasksParalel(
      {required SubTask subtask, required int listSubtasksIndex}) async {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));

    final list = state.listSubtasks;
    var listAt = list[listSubtasksIndex];
    for (var i = 0; i < listAt.length; i++) {
      listAt[i].isParallel = true;
      listAt[i].index = subtask.index;
    }
    listAt.add(subtask);

    list.replaceRange(listSubtasksIndex, listSubtasksIndex + 1, [listAt]);

    emit(state.copyWith(
        categoryUpdate: CategoryUpdate.updated,
        listSubtasks: list,
        lastParallelIndex: subtask.index));
  }

  void saveSubtasks({
    required int categoryId,
    required int roleId,
    required String name,
    required int standardTime,
    required bool isParallel,
    required bool isPreparation,
    required int subtasksIndex,
    required int listSubtasksIndex,
  }) {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));

    var list = state.listSubtasks;
    var listAt = list[listSubtasksIndex];
    var subt = listAt[subtasksIndex];

    final SubTask subTask = SubTask(
        uuid: subt.uuid,
        categoryId: categoryId,
        roleId: roleId,
        index: subt.index,
        name: name,
        standardTime: standardTime,
        isParallel: isParallel,
        isPreparation: isPreparation);

    listAt.replaceRange(subtasksIndex, subtasksIndex + 1, [subTask]);
    list.replaceRange(listSubtasksIndex, listSubtasksIndex + 1, [listAt]);

    emit(state.copyWith(
      categoryUpdate: CategoryUpdate.updated,
      listSubtasks: list,
    ));
  }

  void deleteSubtask({
    required int subtasksIndex,
    required int listSubtasksIndex,
  }) {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));
    var list = state.listSubtasks;
    var listAt = list[listSubtasksIndex];
    listAt.removeAt(subtasksIndex);
    if (listAt.isEmpty) {
      list.removeAt(listSubtasksIndex);
    } else {
      if (listAt.length == 1) {
        listAt.first.index = null;
        listAt.first.isParallel = false;
      }
      list.replaceRange(listSubtasksIndex, listSubtasksIndex + 1, [listAt]);
    }

    emit(state.copyWith(
      categoryUpdate: CategoryUpdate.updated,
      listSubtasks: list,
    ));
  }

  void addSubtaskParalel({required SubTask subtask, required int listIndex}) {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));
    final listSubt = state.listSubtasks;
    final list = state.listSubtasks[listIndex];
    list.add(subtask);
    listSubt.replaceRange(listIndex, listIndex + 1, [list]);
    emit(state.copyWith(
        categoryUpdate: CategoryUpdate.updated, listSubtasks: listSubt));
  }

  Future<void> postAllSubtask() async {
    emit(state.copyWith(categoryStatus: CategoryUpdateStatus.loading));
    if (state.listSubtasks.isNotEmpty) {
      try {
        List<Map<String, dynamic>> allSubtaks = [];
        for (var i = 0; i < state.listSubtasks.length; i++) {
          for (var j = 0; j < state.listSubtasks[i].length; j++) {
            allSubtaks.add(state.listSubtasks[i][j].toJson());
          }
        }
        final BaseResponse response =
            await _repo.addSubtaskCategoryR(subtasks: allSubtaks);

        if (response.statusCode == 200) {
          emit(state.copyWith(categoryStatus: CategoryUpdateStatus.updated));
        } else {
          emit(state.copyWith(categoryStatus: CategoryUpdateStatus.failed));
        }
      } catch (e) {
        emit(state.copyWith(categoryStatus: CategoryUpdateStatus.failed));
      }
    } else {
      CustomToast.showToastError('Subtask tidak boleh kosong');
      emit(state.copyWith(categoryStatus: CategoryUpdateStatus.failed));
    }
  }
}
