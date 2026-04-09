import 'package:quick_change_over/models/base_response.dart';

import '../helpers/base_repository.dart';
import '../models/category.dart';
import '../utils/api.dart';

class CategoryRepository extends BaseRepository {
  Future<BaseResponse> getCategoryListR(
      {required String search, required int page}) async {
    final response = await fetch(kApiCategory,
        queryParameters: {'search': search, 'page': page, 'per_page': 50});

    if (response.statusCode == 200) {
      final List<Category> data =
          List.from(response.data).map((e) => Category.fromJson(e)).toList();

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> getCategorySubtasksR({required int categoryId}) async {
    final response = await fetch(kApiSubtasks);

    if (response.statusCode == 200) {
      final List<Category> data =
          List.from(response.data).map((e) => Category.fromJson(e)).toList();

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> getCategoryDetailR({required String uuid}) async {
    final response = await fetch('$kApiCategory/$uuid');

    if (response.statusCode == 200) {
      final Category data = Category.fromJson(response.data);

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> deleteCategoryR({required String uuid}) async {
    final response = await delete('$kApiCategory/$uuid');

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> editCategoryNameR(
      {required String uuid, required String name}) async {
    final response =
        await put('$kApiCategory/$uuid', queryParameters: {'name': name});

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> addCategoryR({required String name}) async {
    final response = await post(kApiCategory, queryParameters: {'name': name});

    if (response.statusCode == 200) {
      final data = Category.fromJson(response.data);
      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> editSubtaskCategoryR({
    required String uuid,
    required String name,
    required int standartTime,
    required int roleId,
    required bool isPreparation,
  }) async {
    final response = await put('$kApiSubtasks/$uuid', data: {
      'name': name,
      'standard_time': standartTime,
      'role_id': roleId,
      'is_preparation': isPreparation
    });

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> addSubtaskCategoryR(
      {required List<Map<String, dynamic>> subtasks}) async {
    final response = await post(kApiSubtasksBulk, data: subtasks);

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }
}
