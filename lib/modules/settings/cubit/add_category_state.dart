part of 'add_category_cubit.dart';

enum CategoryUpdate { initial, loading, updated, failed }

enum CategoryUpdateStatus { initial, loading, updated, failed }

extension CategoryUpdateX on CategoryUpdate {
  bool get isInitial => this == CategoryUpdate.initial;
  bool get isUpdated => this == CategoryUpdate.updated;
  bool get isLoading => this == CategoryUpdate.loading;
  bool get isFailed => this == CategoryUpdate.failed;
}

extension CategoryUpdateStatusX on CategoryUpdateStatus {
  bool get isInitial => this == CategoryUpdateStatus.initial;
  bool get isUpdated => this == CategoryUpdateStatus.updated;
  bool get isLoading => this == CategoryUpdateStatus.loading;
  bool get isFailed => this == CategoryUpdateStatus.failed;
}

final class AddCategoryState extends Equatable {
  AddCategoryState({
    this.categoryUpdate = CategoryUpdate.initial,
    this.categoryStatus = CategoryUpdateStatus.initial,
    Category? category,
    List<List<SubTask>>? listSubtasks,
    int? lastParallelIndex,
  })  : category = category ?? Category(),
        listSubtasks = listSubtasks ?? <List<SubTask>>[],
        lastParallelIndex = lastParallelIndex ?? 0;

  final Category category;
  final CategoryUpdate categoryUpdate;
  final CategoryUpdateStatus categoryStatus;
  final List<List<SubTask>> listSubtasks;
  final int lastParallelIndex;

  AddCategoryState copyWith({
    CategoryUpdate? categoryUpdate,
    CategoryUpdateStatus? categoryStatus,
    Category? category,
    List<List<SubTask>>? listSubtasks,
    int? lastParallelIndex,
  }) {
    return AddCategoryState(
      categoryUpdate: categoryUpdate ?? this.categoryUpdate,
      categoryStatus: categoryStatus ?? this.categoryStatus,
      category: category ?? this.category,
      listSubtasks: listSubtasks ?? this.listSubtasks,
      lastParallelIndex: lastParallelIndex ?? this.lastParallelIndex,
    );
  }

  @override
  List<Object> get props => [
        categoryUpdate,
        category,
        listSubtasks,
        lastParallelIndex,
        categoryStatus
      ];
}
