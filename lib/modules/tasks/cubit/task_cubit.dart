import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/task_repository.dart';

import '../../../models/task.dart';

part 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  String? selectedCategory; // Update selectedCategory
  TaskCubit() : super(TaskState());

  final _repo = TaskRepository();

  Future<void> loadMore({required DateTime dateTime, String? category}) async {
    // Don't load more if we're already loading
    if (state.paginationStatus == TaskPaginationStatus.loading) return;
    // Don't load more if the last page had no items or less than expected
    if (state.taskList.isEmpty || state.taskList.length < 10) return;
    
    emit(state.copyWith(paginationStatus: TaskPaginationStatus.loading));
    await getTaskList(
        page: state.page + 1, dateTime: dateTime, category_name: category);
  }

Future<void> initialLoad({required DateTime dateTime, String? category}) async {
  emit(state.copyWith(status: TaskStatus.loading));
    selectedCategory = category ?? 'All'; // Update selectedCategory
  if (category == 'All') {
    await getTaskList(page: 1, dateTime: dateTime);
  } else {
    await getTaskList(page: 1, dateTime: dateTime, category_name: category);
  }
}


void filterTaskByCategory(String? category) {
  List<Task> filteredTasks;

  if (category == null || category.isEmpty || category == 'All') {
    // Show all tasks if category is null, empty, or 'All'
    filteredTasks = state.taskList;
  } else {
    // Filter tasks by the selected category
    filteredTasks = state.taskList
        .where((task) => task.category == category)
        .toList();
  }
  
  emit(state.copyWith(taskList: filteredTasks));
}



  Future<void> getTaskList({
    required int page,
    required DateTime dateTime,
    String? category_name, // Make category_name optional
  }) async {
    try {
      final response = await _repo.getTaskListR(page: page, dateTime: dateTime);

      if (response.statusCode == 200) {
        final list = response.data as List<Task>;
        
        // If no more items returned, don't update the state
        if (list.isEmpty && page > 1) {
          emit(state.copyWith(
            paginationStatus: TaskPaginationStatus.initial,
          ));
          return;
        }

        List<Task> filteredList = category_name != null
            ? list.where((task) => task.category == category_name).toList()
            : list;

        List<Task> currentList = state.taskList;

        if (page == 1) {
          currentList = filteredList;
        } else {
          currentList.addAll(filteredList);
        }

        emit(state.copyWith(
            status: TaskStatus.success,
            paginationStatus: TaskPaginationStatus.initial,
            taskList: currentList,
            page: page));
      } else {
        emit(state.copyWith(status: TaskStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: TaskStatus.failed));
    }
  }
}
