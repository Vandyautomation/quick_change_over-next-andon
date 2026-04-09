part of 'category_cubit.dart';

enum CategoryPaginationStatus { initial, loading }

enum CategoryStatus { initial, loading, success, failed }

enum CategoryUpdate { initial, loading, updated, failed }

extension CategoryStatusX on CategoryStatus {
  bool get isInitial => this == CategoryStatus.initial;
  bool get isLoading => this == CategoryStatus.loading;
  bool get isSuccess => this == CategoryStatus.success;
  bool get isFailed => this == CategoryStatus.failed;
}

extension CategoryPaginationStatusX on CategoryPaginationStatus {
  bool get isCategoryial => this == CategoryPaginationStatus.initial;
  bool get isLoading => this == CategoryPaginationStatus.loading;
}

extension CategoryUpdateX on CategoryUpdate {
  bool get isInitial => this == CategoryUpdate.initial;
  bool get isUpdated => this == CategoryUpdate.updated;
  bool get isLoading => this == CategoryUpdate.loading;
  bool get isFailed => this == CategoryUpdate.failed;
}

final class CategoryState extends Equatable {
  CategoryState({
    this.status = CategoryStatus.initial,
    this.paginationStatus = CategoryPaginationStatus.initial,
    this.categoryUpdate = CategoryUpdate.initial,
    List<Category>? categoryList,
    int? page,
  })  : categoryList = categoryList ?? [],
        page = page ?? 1;

  final CategoryStatus status;
  final CategoryPaginationStatus paginationStatus;
  final CategoryUpdate categoryUpdate;
  final List<Category> categoryList;
  final int page;

  CategoryState copyWith({
    CategoryStatus? status,
    CategoryPaginationStatus? paginationStatus,
    CategoryUpdate? categoryUpdate,
    List<Category>? categoryList,
    int? page,
  }) {
    return CategoryState(
      status: status ?? this.status,
      categoryUpdate: categoryUpdate ?? this.categoryUpdate,
      paginationStatus: paginationStatus ?? this.paginationStatus,
      categoryList: categoryList ?? this.categoryList,
      page: page ?? this.page,
    );
  }

  @override
  List<Object> get props =>
      [status, paginationStatus, categoryList, page, categoryUpdate];
}
