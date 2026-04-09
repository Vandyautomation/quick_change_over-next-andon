import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/category_repository.dart';

import '../../../models/category.dart';

part 'category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit() : super(CategoryState());

  final _repo = CategoryRepository();

  Timer? _debounce;

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      initialLoad(search: query);
    });
  }

  Future<void> loadMore({String? search}) async {
    emit(state.copyWith(paginationStatus: CategoryPaginationStatus.loading));
    await getCategoryList(page: state.page + 1, search: search);
  }

  Future<void> initialLoad({
    String? search,
  }) async {
    emit(state.copyWith(status: CategoryStatus.loading));
    await getCategoryList(page: 1, search: search);
  }

  Future<void> getCategoryList({
    required int page,
    String? search,
  }) async {
    try {
      final response =
          await _repo.getCategoryListR(search: search ?? '', page: page);

      if (response.statusCode == 200) {
        final list = response.data as List<Category>;
        List<Category> currentList = state.categoryList;

        if (page == 1) {
          currentList = list;
        } else {
          currentList.addAll(list);
        }

        emit(state.copyWith(
            status: CategoryStatus.success,
            paginationStatus: CategoryPaginationStatus.initial,
            categoryList: currentList,
            page: page));
      } else {
        emit(state.copyWith(status: CategoryStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: CategoryStatus.failed));
    }
  }

  Future<void> deleteCategory({required String uuid}) async {
    emit(state.copyWith(categoryUpdate: CategoryUpdate.loading));
    try {
      final response = await _repo.deleteCategoryR(uuid: uuid);

      if (response.statusCode == 200) {
        emit(state.copyWith(categoryUpdate: CategoryUpdate.updated));
        emit(state.copyWith(categoryUpdate: CategoryUpdate.initial));
      } else {
        emit(state.copyWith(categoryUpdate: CategoryUpdate.failed));
        emit(state.copyWith(categoryUpdate: CategoryUpdate.initial));
      }
    } catch (e) {
      emit(state.copyWith(categoryUpdate: CategoryUpdate.failed));
      emit(state.copyWith(categoryUpdate: CategoryUpdate.initial));
    }
  }
}
